import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/app_settings.dart';

part 'settings_state.freezed.dart';

@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(true) bool loading,
    AppSettings? settings,
  }) = _SettingsState;
}
