// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProgressController)
final progressControllerProvider = ProgressControllerProvider._();

final class ProgressControllerProvider
    extends $NotifierProvider<ProgressController, ProgressState> {
  ProgressControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressControllerHash();

  @$internal
  @override
  ProgressController create() => ProgressController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProgressState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProgressState>(value),
    );
  }
}

String _$progressControllerHash() =>
    r'7be604b0f7876962bea0fcd15b43ff495ea995a4';

abstract class _$ProgressController extends $Notifier<ProgressState> {
  ProgressState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProgressState, ProgressState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProgressState, ProgressState>,
              ProgressState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
