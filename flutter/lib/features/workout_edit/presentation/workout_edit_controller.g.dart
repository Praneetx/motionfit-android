// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_edit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkoutEditController)
final workoutEditControllerProvider = WorkoutEditControllerProvider._();

final class WorkoutEditControllerProvider
    extends $NotifierProvider<WorkoutEditController, WorkoutEditState> {
  WorkoutEditControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutEditControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutEditControllerHash();

  @$internal
  @override
  WorkoutEditController create() => WorkoutEditController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutEditState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutEditState>(value),
    );
  }
}

String _$workoutEditControllerHash() =>
    r'23f61edac6bc970c5ac259057af6df84c6afd88d';

abstract class _$WorkoutEditController extends $Notifier<WorkoutEditState> {
  WorkoutEditState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkoutEditState, WorkoutEditState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkoutEditState, WorkoutEditState>,
              WorkoutEditState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
