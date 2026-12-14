// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'steps_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StepsController)
final stepsControllerProvider = StepsControllerProvider._();

final class StepsControllerProvider
    extends $NotifierProvider<StepsController, StepsState> {
  StepsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stepsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stepsControllerHash();

  @$internal
  @override
  StepsController create() => StepsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StepsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StepsState>(value),
    );
  }
}

String _$stepsControllerHash() => r'555d29ae9236fd9b2fad9f772596fde7d8222bb1';

abstract class _$StepsController extends $Notifier<StepsState> {
  StepsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StepsState, StepsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StepsState, StepsState>,
              StepsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
