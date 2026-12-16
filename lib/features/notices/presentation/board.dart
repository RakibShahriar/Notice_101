import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
part 'board.freezed.dart';
part 'board.g.dart';

@Riverpod(keepAlive: true)
Repository repository(Ref ref) => throw UnimplementedError();

@freezed
abstract class Board with _$Board {
  const Board._();
  const factory Board({
    @Default([]) List<Notice> items,
    @Default({}) Set<String> pending,
    @Default(false) bool busy,
    @Default(false) bool failed,
    @Default(false) bool unread,
    String? open,
    Category? category,
    ({String key, Future<void> Function() retry})? alert,
  }) = _Board;
  int get count => items.where((n) => !n.isRead).length;
  Iterable<Notice> get visible => items.where(
    (n) =>
        (category == null || category == n.category) &&
        (!unread || !n.isRead || open == n.id),
  );
}

@Riverpod(keepAlive: true)
class Controller extends _$Controller {
  late Repository repo;
  Completer<void>? idle;
  Future<void>? loading;
  @override
  Board build() {
    repo = ref.watch(repositoryProvider);
    scheduleMicrotask(() {
      if (ref.mounted) refresh();
    });
    return const Board(busy: true);
  }

  void filter(bool unread, Category? category) =>
      state = state.copyWith(unread: unread, category: category, open: null);
  Future<void> refresh() =>
      loading ??= _load().whenComplete(() => loading = null);
  Future<void> _load() async {
    while (idle != null) {
      await idle!.future;
    }
    if (!ref.mounted) return;
    state = state.copyWith(busy: true, failed: false);
    try {
      final data = await repo.fetch();
      if (ref.mounted) {
        state = state.copyWith(items: data, busy: false, open: null);
      }
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          busy: false,
          failed: true,
          alert: state.items.isEmpty
              ? null
              : (key: 'loadError', retry: refresh),
        );
      }
    }
  }

  void tap(Notice n) {
    if (state.busy) return;
    final opening = state.open != n.id;
    state = state.copyWith(open: opening ? n.id : null);
    if (opening && !n.isRead) save(n.id);
  }

  final revisions = <String, int>{};
  int sequence = 0;
  bool bulk = false;
  Future<void> toggle(Notice n) =>
      save(n.id, value: !n.isRead, offerUndo: true);

  Future<void> save(
    String? id, {
    bool value = true,
    bool offerUndo = false,
    int? expected,
  }) async {
    if (state.busy && loading != null) await loading;
    if (!ref.mounted ||
        state.busy ||
        bulk ||
        state.pending.contains(id) ||
        (id == null && idle != null)) {
      return;
    }
    // An old snackbar must not undo a more recent edit to this notice.
    if (expected != null &&
        (id == null ? sequence : revisions[id]) != expected) {
      return;
    }
    final ids = state.items
        .where((n) => n.isRead != value && (id == null || n.id == id))
        .map((n) => n.id)
        .toSet();
    if (ids.isEmpty) return;
    bulk = id == null;
    final version = ++sequence;
    for (final key in ids) {
      revisions[key] = version;
    }
    idle ??= Completer<void>();
    List<Notice> mark(bool value) => [
      for (final n in state.items)
        ids.contains(n.id) ? n.copyWith(isRead: value) : n,
    ];
    state = state.copyWith(
      items: mark(value),
      open: id == null || (offerUndo && state.open == id) ? null : state.open,
      pending: {...state.pending, ...ids},
    );
    try {
      final stored = await repo.read(id, value: value);
      if (ref.mounted && stored && offerUndo) {
        state = state.copyWith(
          alert: (
            key: value ? 'didRead' : 'didUnread',
            retry: () => save(id, value: !value, expected: version),
          ),
        );
      }
      if (ref.mounted && !stored) warning();
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          items: mark(!value),
          alert: (
            key: value ? 'saveError' : 'unreadError',
            retry: () =>
                save(id, value: value, offerUndo: offerUndo, expected: version),
          ),
        );
      }
    } finally {
      if (ref.mounted) {
        if (id == null) bulk = false;
        state = state.copyWith(pending: state.pending.difference(ids));
        if (state.pending.isEmpty) {
          idle!.complete();
          idle = null;
        }
      }
    }
  }

  void warning() => state = state.copyWith(
    alert: (
      key: 'storage',
      retry: () async {
        if (!await repo.persist() && ref.mounted) warning();
      },
    ),
  );
  Future<void> reset() async {
    if (idle != null || state.busy) return;
    revisions.clear();
    sequence++;
    state = const Board(busy: true);
    try {
      await repo.reset();
      await refresh();
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          busy: false,
          failed: true,
          alert: (key: 'storage', retry: reset),
        );
      }
    }
  }
}
