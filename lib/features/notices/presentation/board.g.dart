// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'board.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(repository)
final repositoryProvider = RepositoryProvider._();

final class RepositoryProvider
    extends $FunctionalProvider<Repository, Repository, Repository>
    with $Provider<Repository> {
  RepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'repositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$repositoryHash();

  @$internal
  @override
  $ProviderElement<Repository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Repository create(Ref ref) {
    return repository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Repository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Repository>(value),
    );
  }
}

String _$repositoryHash() => r'85d67347b8b4aa5c7a936500d20dbd81bbd86533';

@ProviderFor(Controller)
final controllerProvider = ControllerProvider._();

final class ControllerProvider extends $NotifierProvider<Controller, Board> {
  ControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'controllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$controllerHash();

  @$internal
  @override
  Controller create() => Controller();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Board value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Board>(value),
    );
  }
}

String _$controllerHash() => r'4edc8de16e0fdc7189b703499dfa283985991f92';

abstract class _$Controller extends $Notifier<Board> {
  Board build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Board, Board>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Board, Board>,
              Board,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
