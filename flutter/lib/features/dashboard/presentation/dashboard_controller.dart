import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/strings.dart';
import 'dashboard_state.dart';

part 'dashboard_controller.g.dart';

@riverpod
class DashboardController extends _$DashboardController {
  int _requestId = 0;

  @override
  DashboardState build() => const DashboardState();

  Future<void> start(String dateIso) async {
    final requestId = ++_requestId;
    final completed = await ref
        .read(settingsRepositoryProvider)
        .isOnboardingCompleted();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    if (!completed) {
      state = DashboardState(
        loading: false,
        onboardingCompleted: false,
        dateIso: dateIso,
      );
      return;
    }
    await _loadDashboard(dateIso, requestId);
  }

  Future<void> load(String dateIso) async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true, dateIso: dateIso, errorMessage: null);
    await _loadDashboard(dateIso, requestId);
  }

  Future<void> _loadDashboard(String dateIso, int requestId) async {
    final result = await ref
        .read(dashboardRepositoryProvider)
        .loadResult(dateIso);
    final completed = await ref
        .read(settingsRepositoryProvider)
        .isOnboardingCompleted();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    if (!completed) {
      state = DashboardState(
        loading: false,
        onboardingCompleted: false,
        dateIso: dateIso,
      );
      return;
    }
    final data = result.data;
    if (result.isSuccess && data != null) {
      state = DashboardState(
        loading: false,
        onboardingCompleted: true,
        dateIso: dateIso,
        data: data,
      );
    } else {
      state = DashboardState(
        loading: false,
        onboardingCompleted: true,
        dateIso: dateIso,
        errorMessage: result.errorMessage ?? AppStrings.dashboardError,
      );
    }
  }
}
