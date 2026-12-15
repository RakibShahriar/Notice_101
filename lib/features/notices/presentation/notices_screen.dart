import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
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
            action: SnackBarAction(label: t('retry'), onPressed: next.retry),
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
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 10,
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
                                            ? 'English'
                                            : v == 'bn'
                                            ? 'বাংলা'
                                            : t(v),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          if (!waiting && !error)
                            Wrap(
                              spacing: 6,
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
                              spacing: 6,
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
                        contentPadding: const EdgeInsets.all(16),
                        leading: const CircleAvatar(),
                        title: LinearProgressIndicator(
                          value: 0,
                          minHeight: 14,
                          color: colors.surfaceContainerHighest,
                        ),
                        subtitle: const FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: .55,
                          child: LinearProgressIndicator(
                            value: 0,
                            minHeight: 10,
                          ),
                        ),
                      ),
                    )
                  else if (rows.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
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
                            const SizedBox(height: 16),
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
                      padding: const EdgeInsets.all(12),
                      sliver: SliverList.builder(
                        itemCount: rows.length,
                        itemBuilder: (_, i) {
                          final n = rows[i];
                          return NoticeCard(
                            key: ValueKey(n.id),
                            notice: n,
                            expanded: b.open == n.id,
                            onTap: () => ctrl.tap(n),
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
    required this.expanded,
    required this.onTap,
  });
  final Notice notice;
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
              padding: const EdgeInsets.all(14),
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
                      const SizedBox(width: 12),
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
                              spacing: 8,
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
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        color: c.outline,
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const Divider(height: 24),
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
