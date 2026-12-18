import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:material_ui/material_ui.dart';

import 'theme/wise_colors.dart';
import 'theme/wise_dimens.dart';
import 'theme/wise_typography.dart';

OverlayEntry? _currentEntry;
Timer? _timer;

/// Shows one transient message at a time in the root overlay, matching the
/// native app-wide toast (it survives navigation and never blocks touches).
void showToast(BuildContext context, String message, {bool long = false}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    return;
  }
  _timer?.cancel();
  final previous = _currentEntry;
  if (previous != null && previous.mounted) {
    previous.remove();
  }
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (BuildContext overlayContext) {
      final bottomInset = MediaQuery.paddingOf(overlayContext).bottom;
      return Positioned(
        left: WiseDimens.spaceXl,
        right: WiseDimens.spaceXl,
        bottom: WiseDimens.navContentPadding - WiseDimens.spaceXs + bottomInset,
        child: IgnorePointer(
          child: Center(
            child: Material(
              color: WiseColors.surfaceTop,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(WiseDimens.radiusLg),
                side: const BorderSide(
                  color: WiseColors.hairline,
                  width: WiseDimens.hairline,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WiseDimens.spaceLg,
                  vertical: WiseDimens.spaceMd,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: WiseType.secondary.copyWith(
                      color: WiseColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  _currentEntry = entry;
  overlay.insert(entry);
  _timer = Timer(Duration(milliseconds: long ? 6000 : 3500), () {
    _timer = null;
    if (entry.mounted) {
      entry.remove();
    }
    if (_currentEntry == entry) {
      _currentEntry = null;
    }
  });
}

/// Sends an accessibility announcement (native `announceForAccessibility`).
Future<void> announce(BuildContext context, String message) {
  return SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
}
