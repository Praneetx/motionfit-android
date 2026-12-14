import 'package:material_ui/material_ui.dart';

import 'top_destination.dart';

/// Exposes the shell's tab switching to every tab screen's FloatingNavBar.
class AppTabScope extends InheritedWidget {
  const AppTabScope({super.key, required this.goTo, required super.child});

  final ValueChanged<TopDestination> goTo;

  static AppTabScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppTabScope>();
    assert(scope != null, 'AppTabScope must be provided by the app shell.');
    return scope!;
  }

  @override
  bool updateShouldNotify(covariant AppTabScope oldWidget) =>
      goTo != oldWidget.goTo;
}
