import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_dimens.dart';

/// Screen padding that keeps the 20dp phone gutters on compact widths and
/// widens the side gutters on tablets and landscape so the content column
/// never grows past [WiseDimens.maxContentWidth].
EdgeInsets wiseScreenPadding(
  BuildContext context, {
  required double top,
  required double bottom,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final side = width > WiseDimens.maxContentWidth + WiseDimens.screenMargin * 2
      ? (width - WiseDimens.maxContentWidth) / 2
      : WiseDimens.screenMargin;
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}
