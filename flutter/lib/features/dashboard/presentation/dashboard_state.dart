import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/dashboard_data.dart';

part 'dashboard_state.freezed.dart';

@freezed
abstract class DashboardState with _$DashboardState {
  const factory DashboardState({
    @Default(true) bool loading,
    bool? onboardingCompleted,
    String? dateIso,
    DashboardData? data,
    String? errorMessage,
  }) = _DashboardState;
}
