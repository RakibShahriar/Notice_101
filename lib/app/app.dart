import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

import 'package:shared_preferences/shared_preferences.dart';

final preferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);
final modeProvider = NotifierProvider<Mode, ThemeMode>(Mode.new);

class Mode extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.values.firstWhere(
    (m) => m.name == ref.watch(preferencesProvider).getString('theme'),
    orElse: () => ThemeMode.system,
  );
  Future<bool> select(ThemeMode mode) async {
    state = mode;
    try {
      return await ref.read(preferencesProvider).setString('theme', mode.name);
    } catch (_) {
      return false;
    }
  }
}

class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr('notices.title'),
      routerConfig: ref.watch(appRouterProvider),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        EasyLocalization.of(context)!.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: noticeTheme(Brightness.light),
      darkTheme: noticeTheme(Brightness.dark),
      themeMode: ref.watch(modeProvider),
    );
  }
}
