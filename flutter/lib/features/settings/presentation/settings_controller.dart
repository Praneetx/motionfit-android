import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import 'settings_state.dart';

part 'settings_controller.g.dart';

@riverpod
class SettingsController extends _$SettingsController {
  int _requestId = 0;

  @override
  SettingsState build() => const SettingsState();

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true);
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    state = SettingsState(loading: false, settings: settings);
  }

  Future<OperationResult> saveReminder(
    bool enabled,
    int hour,
    int minute,
  ) async {
    final result = await ref
        .read(settingsRepositoryProvider)
        .saveReminder(enabled, hour, minute);
    if (result.isSuccess) {
      await _reloadQuietly();
    }
    return result;
  }

  Future<OperationResult> setAutoStepsEnabled(bool enabled) async {
    final result = await ref
        .read(settingsRepositoryProvider)
        .setAutoStepsEnabled(enabled);
    if (result.isSuccess) {
      await _reloadQuietly();
    }
    return result;
  }

  Future<OperationResult> clearAllData() async {
    await ref.read(runningSessionRepositoryProvider).discard();
    final result = await ref.read(dataResetRepositoryProvider).clearAllData();
    if (result.isSuccess) {
      await _reloadQuietly();
    }
    return result;
  }

  Future<void> _reloadQuietly() async {
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    if (!ref.mounted) {
      return;
    }
    state = SettingsState(loading: false, settings: settings);
  }
}
