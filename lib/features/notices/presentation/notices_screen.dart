import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/theme.dart';
import '../domain/notice.dart';
import 'board.dart';

String digits(BuildContext c, Object number) => c.locale.languageCode == 'bn'
    ? number.toString().replaceAllMapped(
        RegExp('[0-9]'),
        (m) => '০১২৩৪৫৬৭৮৯'[int.parse(m[0]!)],
      )
    : number.toString();

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(controllerProvider);
    final ctrl = ref.read(controllerProvider.notifier);
    final t = context.tr;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rows = b.visible.toList();
    ref.listen(controllerProvider.select((s) => s.alert), (old, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t(next.key)),
            persist: false,
            action: SnackBarAction(
              label: t(
                next.key == 'didRead' || next.key == 'didUnread'
                    ? 'undo'
                    : 'retry',
              ),
              onPressed: next.retry,
            ),
          ),
        );
      }
    });
    final waiting = b.busy && b.items.isEmpty;
    final error = b.failed && b.items.isEmpty;
    final title = error
        ? 'loadError'
        : b.items.isEmpty
        ? 'notices.emptyTitle'
        : b.unread && b.count == 0
        ? 'caught'
        : 'none';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: RefreshIndicator(
              onRefresh: ctrl.refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.medium,
                        AppSpacing.inset,
                        AppSpacing.small,
                        AppSpacing.tiny,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.gap,
                                  children: [
                                    Text(
                                      t('notices.title'),
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (b.items.isNotEmpty)
                                      Semantics(
                                        label:
                                            '${digits(context, b.count)} ${t('unread')}',
                                        excludeSemantics: true,
                                        child: Badge(
                                          backgroundColor: colors.error,
                                          label: Text(digits(context, b.count)),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (kDebugMode)
                                IconButton(
                                  tooltip: t('demo'),
                                  onPressed: () => showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (_) => const Demo(),
                                  ),
                                  icon: const Icon(Icons.tune),
                                ),
                              PopupMenuButton<String>(
                                tooltip: t('settings'),
                                onSelected: (v) async {
                                  if (v == 'en' || v == 'bn') {
                                    await context.setLocale(Locale(v));
                                    return;
                                  }
                                  final ok = await ref
                                      .read(modeProvider.notifier)
                                      .select(ThemeMode.values.byName(v));
                                  if (!ok && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(context.tr('storage')),
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (_) => [
                                  for (final v in [
                                    'en',
                                    'bn',
                                    'system',
                                    'light',
                                    'dark',
                                  ])
                                    CheckedPopupMenuItem(
                                      value: v,
                                      checked:
                                          v == context.locale.languageCode ||
                                          v == ref.read(modeProvider).name,
                                      child: Text(
                                        v == 'en'
                                            ? t('english')
                                            : v == 'bn'
                                            ? t('bangla')
                                            : t(v),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          if (!waiting && !error)
                            Wrap(
                              spacing: AppSpacing.chip,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final u in [false, true])
                                  ChoiceChip(
                                    label: Text(t(u ? 'unread' : 'all')),
                                    selected: b.unread == u,
                                    showCheckmark: false,
                                    onSelected: (_) =>
                                        ctrl.filter(u, b.category),
                                  ),
                                TextButton(
                                  onPressed:
                                      b.busy ||
                                          b.pending.isNotEmpty ||
                                          b.count == 0
                                      ? null
                                      : () => ctrl.save(null),
                                  child: Text(t('mark')),
                                ),
                              ],
                            ),
                          if (!waiting && !error)
                            Wrap(
                              spacing: AppSpacing.chip,
                              children: [
                                for (final category in Category.values)
                                  FilterChip(
                                    label: Text(t(category.name)),
                                    selected: b.category == category,
                                    onSelected: (on) => ctrl.filter(
                                      b.unread,
                                      on ? category : null,
                                    ),
                                  ),
                              ],
                            ),
                          if (b.busy && !waiting)
                            const LinearProgressIndicator(),
                        ],
                      ),
                    ),
                  ),
                  if (waiting)
                    SliverList.builder(
                      itemCount: 6,
                      itemBuilder: (_, i) => ListTile(
                        contentPadding: const EdgeInsets.all(AppSpacing.medium),
                        leading: const CircleAvatar(),
                        title: LinearProgressIndicator(
                          value: 0,
                          minHeight: AppSpacing.card,
                          color: colors.surfaceContainerHighest,
                        ),
                        subtitle: const FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: .55,
                          child: LinearProgressIndicator(
                            value: 0,
                            minHeight: AppSpacing.gap,
                          ),
                        ),
                      ),
                    )
                  else if (rows.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.large),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: error
                                  ? colors.errorContainer
                                  : colors.primaryContainer,
                              child: Icon(
                                error
                                    ? Icons.warning_amber_rounded
                                    : Icons.campaign_outlined,
                                size: 36,
                                color: error
                                    ? colors.onErrorContainer
                                    : colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                            Text(
                              t(title),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),
                            if (b.items.isEmpty)
                              Text(
                                t(error ? 'hint' : 'notices.emptyBody'),
                                textAlign: TextAlign.center,
                              ),
                            if (error)
                              FilledButton(
                                onPressed: ctrl.refresh,
                                child: Text(t('retry')),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.inset),
                      sliver: SliverList.builder(
                        itemCount: rows.length,
                        itemBuilder: (_, i) {
                          final n = rows[i];
                          final toggle =
                              b.busy || b.pending.contains(n.id) || ctrl.bulk
                              ? null
                              : () => ctrl.toggle(n);
                          return Dismissible(
                            key: ValueKey(n.id),
                            direction: toggle == null
                                ? DismissDirection.none
                                : DismissDirection.horizontal,
                            background: Center(
                              child: Text(t(n.isRead ? 'toUnread' : 'toRead')),
                            ),
                            confirmDismiss: (_) async {
                              toggle?.call();
                              return false;
                            },
                            child: NoticeCard(
                              notice: n,
                              toggle: toggle,
                              expanded: b.open == n.id,
                              onTap: () => ctrl.tap(n),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.toggle,
    required this.expanded,
    required this.onTap,
  });
  final Notice notice;
  final VoidCallback? toggle;
  final bool expanded;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final n = notice;
    final bn = context.locale.languageCode == 'bn';
    final t = context.tr;
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final url = Uri.tryParse(n.attachment ?? '');
    final icon = switch (n.category) {
      Category.classes => Icons.videocam_outlined,
      Category.exams => Icons.assignment_outlined,
      Category.general => Icons.campaign_outlined,
    };
    return Semantics(
      expanded: expanded,
      label: n.isRead ? t('read') : null,
      child: Card.outlined(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: n.isRead
                            ? c.surfaceContainerHighest
                            : c.primaryContainer,
                        foregroundColor: n.isRead
                            ? c.onSurfaceVariant
                            : c.primary,
                        child: Icon(icon),
                      ),
                      const SizedBox(width: AppSpacing.inset),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bn ? n.titleBn : n.titleEn,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: n.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                                color: n.isRead
                                    ? c.onSurfaceVariant
                                    : c.onSurface,
                              ),
                            ),
                            Wrap(
                              spacing: AppSpacing.small,
                              children: [
                                Text(
                                  '${digits(context, n.publishedAt.substring(0, 5))} · ${t(n.category.name)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                                if (!n.isRead)
                                  Text(
                                    t('new'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: c.primary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: t(n.isRead ? 'toUnread' : 'toRead'),
                        onPressed: toggle,
                        icon: Icon(
                          n.isRead
                              ? Icons.mark_email_unread_outlined
                              : Icons.drafts_outlined,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const Divider(height: AppSpacing.large),
                    Text(
                      bn ? n.bodyBn : n.bodyEn,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (url != null &&
                        url.scheme == 'https' &&
                        url.host.isNotEmpty)
                      TextButton.icon(
                        icon: const Icon(Icons.attach_file),
                        label: Text(t('attachment')),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(t('attachment')),
                            content: SelectableText(url.toString()),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Demo extends ConsumerWidget {
  const Demo({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(controllerProvider);
    final ctrl = ref.read(controllerProvider.notifier);
    final flags = ref.read(repositoryProvider).switches;
    return SafeArea(
      child: SingleChildScrollView(
        child: StatefulBuilder(
          builder: (context, update) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final f in Fault.values)
                SwitchListTile(
                  title: Text(context.tr(f.name)),
                  value: flags.contains(f),
                  onChanged: (v) => update(() {
                    if (v) {
                      flags.add(f);
                    } else {
                      flags.remove(f);
                    }
                  }),
                ),
              Wrap(
                children: [
                  TextButton(
                    onPressed: b.busy || b.pending.isNotEmpty
                        ? null
                        : () {
                            Navigator.pop(context);
                            ctrl.reset();
                          },
                    child: Text(context.tr('reset')),
                  ),
                  FilledButton(
                    onPressed: b.busy
                        ? null
                        : () {
                            Navigator.pop(context);
                            ctrl.refresh();
                          },
                    child: Text(context.tr('refresh')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
