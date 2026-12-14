import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fired when navigation returns to a tab screen (tab switch or a pushed route
/// closing), so tab screens can reload like the native ON_RESUME reloads.
class NavReturnNotifier extends ChangeNotifier {
  void notifyReturned() => notifyListeners();
}

final navReturnProvider = Provider<NavReturnNotifier>((Ref ref) {
  final notifier = NavReturnNotifier();
  ref.onDispose(notifier.dispose);
  return notifier;
});
