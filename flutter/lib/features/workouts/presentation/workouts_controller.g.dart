// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workouts_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkoutsController)
final workoutsControllerProvider = WorkoutsControllerProvider._();

final class WorkoutsControllerProvider
    extends $NotifierProvider<WorkoutsController, WorkoutsState> {
  WorkoutsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutsControllerHash();

  @$internal
  @override
  WorkoutsController create() => WorkoutsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutsState>(value),
    );
  }
}

String _$workoutsControllerHash() =>
    r'd84022a8741b76a61292fee47860622c6697051a';

abstract class _$WorkoutsController extends $Notifier<WorkoutsState> {
  WorkoutsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkoutsState, WorkoutsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkoutsState, WorkoutsState>,
              WorkoutsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
