import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// Tonal dark text field treatment shared by every form.
class WiseTextField extends StatelessWidget {
  const WiseTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.errorText,
    this.helperText,
    this.hintText,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? errorText;
  final String? helperText;
  final String? hintText;
  final bool enabled;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(WiseDimens.radiusMd),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textCapitalization: textCapitalization,
      autofocus: autofocus,
      style: WiseType.bodyStrong,
      cursorColor: WiseColors.accent,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        errorText: errorText,
        helperText: helperText,
        helperMaxLines: 3,
        errorMaxLines: 3,
        filled: true,
        fillColor: WiseColors.surfaceRaised,
        counterText: '',
        hintStyle: WiseType.body.copyWith(color: WiseColors.textMuted),
        labelStyle: WiseType.secondary.copyWith(color: WiseColors.textSecondary),
        floatingLabelStyle: WiseType.caption.copyWith(
          color: WiseColors.textSecondary,
        ),
        helperStyle: WiseType.caption.copyWith(color: WiseColors.textMuted),
        errorStyle: WiseType.caption.copyWith(color: WiseColors.negative),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WiseDimens.spaceLg,
          vertical: WiseDimens.spaceMd,
        ),
        enabledBorder: _border(WiseColors.hairline, WiseDimens.hairline),
        disabledBorder: _border(
          WiseColors.hairline.withValues(alpha: 0.4),
          WiseDimens.hairline,
        ),
        focusedBorder: _border(WiseColors.accent, WiseDimens.inputFocusStroke),
        errorBorder: _border(WiseColors.negative, WiseDimens.hairline),
        focusedErrorBorder: _border(
          WiseColors.negative,
          WiseDimens.inputFocusStroke,
        ),
      ),
    );
  }
}

/// A text-input shaped dropdown: the tonal input surface with a caption on
/// top and the selected value below it. Replaces the platform spinner while
/// keeping the same look and 48dp touch target.
class WiseDropdownField extends StatelessWidget {
  const WiseDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelect,
    this.fieldKey,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelect;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '',
      position: PopupMenuPosition.under,
      onSelected: onSelect,
      itemBuilder: (BuildContext context) => options
          .map(
            (String option) => PopupMenuItem<String>(
              value: option,
              child: Text(
                option,
                style: WiseType.bodyStrong.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          )
          .toList(),
      child: Container(
        key: fieldKey,
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          color: WiseColors.surfaceRaised,
          borderRadius: BorderRadius.circular(WiseDimens.radiusMd),
          border: Border.all(color: WiseColors.hairline, width: WiseDimens.hairline),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: WiseDimens.spaceLg,
          vertical: WiseDimens.spaceSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(label, style: WiseType.caption),
            const SizedBox(height: WiseDimens.spaceXxs),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    value,
                    style: WiseType.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: WiseDimens.spaceSm),
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: WiseColors.surfaceTop,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.expand_more_rounded,
                    size: 20,
                    color: WiseColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
