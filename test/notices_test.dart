import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/main.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/data/local.dart';
import 'package:notice_101/features/notices/presentation/board.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late Local repo;
  Local create() => Local(prefs, online: () async => true, wait: (_) async {});
  setUp(() async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    prefs = await SharedPreferences.getInstance();
    await EasyLocalization.ensureInitialized();
    repo = create();
  });
  test('fixture, routes, failures, restart and reset', () async {
    final data = await repo.fetch();
    expect(data.map((n) => n.id).toSet().length, 12);
    for (final n in data) {
      expect(Notice.fromJson(n.toJson()), n);
      expect(
        n.publishedAt,
        matches(RegExp(r'^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$')),
      );
      expect([
        n.titleBn,
        n.titleEn,
        n.bodyEn,
        n.bodyBn,
      ], everyElement(isNotEmpty));
    }
    expect(() => Notice.fromJson({}), throwsA(anything));
    expect(await repo.fetch(unread: true), hasLength(7));
    repo.switches.addAll([Fault.load, Fault.save]);
    await expectLater(repo.fetch(), throwsA(anything));
    await expectLater(repo.read('n_001'), throwsA(anything));
    expect(await create().fetch(unread: true), hasLength(7));
    await Future.wait([repo.read('n_001'), repo.read('n_003')]);
    expect(await create().fetch(unread: true), hasLength(5));
    expect((await repo.request('POST', '/notices/read-all'))['updated'], 5);
    expect((await repo.request('POST', '/notices/read-all'))['updated'], 0);
    await repo.read(null);
    expect(await create().fetch(unread: true), isEmpty);
    await repo.reset();
    repo.switches.add(Fault.offline);
    await expectLater(repo.fetch(), throwsA(anything));
    repo.switches.clear();
    expect(await repo.fetch(unread: true), hasLength(7));
  });
  test('overlapping writes isolate rollback and refresh waits', () async {
    final gates = <Completer<void>>[];
    final local = Local(
      prefs,
      online: () async => true,
      wait: (d) async {
        if (d.inSeconds == 0) {
          final gate = Completer<void>();
          gates.add(gate);
          await gate.future;
        }
      },
    );
    final container = ProviderContainer(
      overrides: [repositoryProvider.overrideWithValue(local)],
    );
    addTearDown(container.dispose);
    final ctrl = container.read(controllerProvider.notifier);
    Board current() => container.read(controllerProvider);
    await ctrl.refresh();
    local.switches.add(Fault.save);
    final first = ctrl.save('n_001');
    await ctrl.save('n_001');
    final second = ctrl.save('n_003');
    final refresh = ctrl.refresh();
    expect(current().count, 5);
    while (gates.length < 2) {
      await Future<void>.delayed(Duration.zero);
    }
    gates.last.complete();
    await second;
    expect(current().count, 5);
    gates.first.complete();
    await first;
    await refresh;
    expect(current().count, 6);
    expect(current().items.first.isRead, false);
    local.switches.add(Fault.save);
    final bulk = ctrl.save(null);
    expect(current().count, 0);
    while (gates.length < 3) {
      await Future<void>.delayed(Duration.zero);
    }
    gates.last.complete();
    await bulk;
    expect(current().count, 6);
  });
  test('storage retry keeps confirmed state without another POST', () async {
    var attempts = 0;
    final local = Local(
      prefs,
      online: () async => true,
      wait: (_) async {},
      write: (key, ids) async {
        if (attempts++ == 0) throw StateError('full');
        return prefs.setStringList(key, ids);
      },
    );
    await prefs.setString(Local.key, 'invalid');
    expect(await local.fetch(unread: true), hasLength(7));
    expect(await local.read('n_001'), false);
    expect(await local.fetch(unread: true), hasLength(6));
    local.switches.add(Fault.save);
    expect(await local.persist(), true);
    expect(local.switches, contains(Fault.save));
    expect(await create().fetch(unread: true), hasLength(6));
  });
  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repo),
          preferencesProvider.overrideWithValue(prefs),
        ],
        child: const Notice101(),
      ),
    );
    await tester.pump();
  }

  test(
    'unread survives restart, failed undo retries and stale Undo is harmless',
    () async {
      final container = ProviderContainer(
        overrides: [repositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final ctrl = container.read(controllerProvider.notifier);
      Board current() => container.read(controllerProvider);
      await ctrl.refresh();
      final holiday = current().items[1];
      final first = ctrl.toggle(holiday);
      await ctrl.toggle(holiday);
      await ctrl.save(null);
      expect(current().count, 8);
      await first;
      expect((await create().fetch())[1].isRead, false);
      final undo = current().alert!.retry;
      repo.switches.add(Fault.save);
      await undo();
      expect(current().count, 8);
      await current().alert!.retry();
      expect(current().count, 7);
      await ctrl.toggle(holiday);
      await undo();
      expect(current().count, 8);
      await ctrl.save(null);
      expect(current().count, 0);
    },
  );
  testWidgets('swipe, Undo, accessible toggle and unread filter', (
    tester,
  ) async {
    await mount(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Class rescheduled'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mark read').first);
    await tester.pumpAndSettle();
    expect(find.text('Class rescheduled'), findsNothing);
  });
  testWidgets('delay, expand, rollback, retry, caught up', (tester) async {
    repo = Local(prefs, online: () async => true);
    await mount(tester);
    await tester.pump(const Duration(milliseconds: 4999));
    expect(find.byType(LinearProgressIndicator), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    repo.switches.add(Fault.save);
    await tester.tap(find.text('Class rescheduled'));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);
    expect(find.textContaining("Tomorrow's Math"), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('6'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
    expect(prefs.getStringList(Local.key), hasLength(12));
  });
  testWidgets('debug failure, bulk rollback, retry and reset', (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Demo controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fail next save'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    expect(repo.switches, isEmpty);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byTooltip('Demo controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset demo data'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
  });
  testWidgets('narrow phone with large English and Bangla text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mount(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.element(find.byType(Scaffold)).setLocale(const Locale('bn'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('categories, mock link and retained data after refresh failure', (
    tester,
  ) async {
    await mount(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Class rescheduled'), findsNothing);
    await tester.tap(find.text('Final exam timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Attachment · demo link'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    repo.switches.add(Fault.load);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    unawaited(scope.read(controllerProvider.notifier).refresh());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Final exam timetable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
  testWidgets('load retry, empty, bilingual board and theme', (tester) async {
    repo.switches.addAll([Fault.load, Fault.empty]);
    await mount(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No notices yet'), findsOneWidget);
    final context = tester.element(find.byType(Scaffold));
    final scope = ProviderScope.containerOf(context);
    repo.switches.clear();
    final refreshed = scope.read(controllerProvider.notifier).refresh();
    await tester.pumpAndSettle();
    await refreshed;
    await tester.pumpAndSettle();
    await context.setLocale(const Locale('bn'));
    await scope.read(modeProvider.notifier).select(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });
}
