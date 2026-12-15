import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:notice_101/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Each widget test runs in its own async zone. Reload the translation assets.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('opens /notices and loads both bundled translations', (
    tester,
  ) async {
    await tester.pumpWidget(const Notice101());
    await tester.pumpAndSettle();

    final screen = find.byType(NoticesScreen);
    expect(screen, findsOneWidget);
    final context = tester.element(screen);
    expect(GoRouterState.of(context).uri.path, '/notices');
    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('No notices yet'), findsOneWidget);

    await context.setLocale(const Locale('bn'));
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('এখনও কোনো নোটিশ নেই'), findsOneWidget);
    expect(find.text('No notices yet'), findsNothing);
    expect(
      MaterialLocalizations.of(tester.element(screen)).backButtonTooltip,
      matches(RegExp(r'[\u0980-\u09ff]')),
    );
    expect(GoRouterState.of(tester.element(screen)).uri.path, '/notices');
  });

  testWidgets('follows system brightness on the notices screen', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(const Notice101());
    await tester.pumpAndSettle();

    final screen = find.byType(NoticesScreen);
    expect(Theme.of(tester.element(screen)).brightness, Brightness.light);

    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(screen)).brightness, Brightness.dark);
  });
}
