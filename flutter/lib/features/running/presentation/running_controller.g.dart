// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'running_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Binds the single tracker for the Run route.
///
/// The tracker still owns the clock, sensor baseline and the exactly-once
/// finish transaction. This controller mirrors immutable snapshots, forwards
/// commands and keeps the saved summary on screen.

@ProviderFor(RunningController)
final runningControllerProvider = RunningControllerProvider._();

/// Binds the single tracker for the Run route.
///
/// The tracker still owns the clock, sensor baseline and the exactly-once
/// finish transaction. This controller mirrors immutable snapshots, forwards
/// commands and keeps the saved summary on screen.
final class RunningControllerProvider
    extends $NotifierProvider<RunningController, RunningUiState> {
  /// Binds the single tracker for the Run route.
  ///
  /// The tracker still owns the clock, sensor baseline and the exactly-once
  /// finish transaction. This controller mirrors immutable snapshots, forwards
  /// commands and keeps the saved summary on screen.
  RunningControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'runningControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$runningControllerHash();

  @$internal
  @override
  RunningController create() => RunningController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RunningUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RunningUiState>(value),
    );
  }
}

String _$runningControllerHash() => r'483ef428e78b72f83e5dfdc53a8bcab9034e6976';

/// Binds the single tracker for the Run route.
///
/// The tracker still owns the clock, sensor baseline and the exactly-once
/// finish transaction. This controller mirrors immutable snapshots, forwards
/// commands and keeps the saved summary on screen.

abstract class _$RunningController extends $Notifier<RunningUiState> {
  RunningUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RunningUiState, RunningUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RunningUiState, RunningUiState>,
              RunningUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
