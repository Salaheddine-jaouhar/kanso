import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// Field label above an input: "Note (Optional)" (DESIGN_SYSTEM.md §8).
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.text, this.optionalText});

  final String text;

  /// Muted suffix such as "(Optional)" — localised by the caller.
  final String? optionalText;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: KansoSpacing.sm),
      child: Text.rich(
        TextSpan(
          text: text,
          style: KansoTypography.label.copyWith(color: c.textPrimary),
          children: [
            if (optionalText != null)
              TextSpan(
                text: ' $optionalText',
                style: KansoTypography.label.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The glass box shared by text and select fields.
class _FieldBox extends StatelessWidget {
  const _FieldBox({required this.child, this.leading, this.trailing});

  final Widget child;
  final KansoIconData? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return GlassShadow(
      shadows: context.kanso.shadows.roundButton,
      borderRadius: BorderRadius.circular(KansoRadii.field),
      child: Container(
        constraints: const BoxConstraints(minHeight: KansoSizes.fieldHeight),
        padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.xl),
        decoration: BoxDecoration(
          color: c.glassFill,
          borderRadius: BorderRadius.circular(KansoRadii.field),
          border: Border.all(color: c.glassBorder),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              KansoIcon(
                leading!,
                color: c.iconNeutralFg,
                size: KansoSizes.iconSmall,
              ),
              const SizedBox(width: KansoSpacing.ml),
            ],
            Expanded(child: child),
            if (trailing != null) ...[
              const SizedBox(width: KansoSpacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Single-line text input with a label above it
/// (DESIGN_SYSTEM.md §8 KansoTextField). No Material underline or box.
class KansoTextField extends StatelessWidget {
  const KansoTextField({
    super.key,
    this.label,
    this.optionalText,
    this.placeholder,
    this.controller,
    this.onChanged,
    this.leading,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofocus = false,
    this.onSubmitted,
  });

  final String? label;
  final String? optionalText;
  final String? placeholder;
  final bool autofocus;

  /// The keyboard's Done key.
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final KansoIconData? leading;

  /// e.g. 30 for the name, 80 for notes (INTERACTIONS.md).
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Refuses keystrokes that would make the text invalid (amounts).
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final field = _FieldBox(
      leading: leading,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        autofocus: autofocus,
        maxLength: maxLength,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        // Close the keyboard when tapping outside (INTERACTIONS.md §0).
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: KansoTypography.bodyRegular.copyWith(color: c.textPrimary),
        cursorColor: c.caret,
        decoration: InputDecoration.collapsed(
          hintText: placeholder,
          hintStyle: KansoTypography.bodyRegular.copyWith(
            color: c.textSecondary,
          ),
        ).copyWith(counterText: ''),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(text: label!, optionalText: optionalText),
        field,
      ],
    );
  }
}

/// A field that opens a picker sheet when tapped: date, category, day of
/// month… (DESIGN_SYSTEM.md §8 SelectField).
class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.onTap,
    this.label,
    this.optionalText,
    this.value,
    this.placeholder,
    this.leading,
    this.chevronDown = false,
  });

  final VoidCallback? onTap;
  final String? label;
  final String? optionalText;

  /// The chosen value; when null, [placeholder] is shown muted.
  final String? value;
  final String? placeholder;
  final KansoIconData? leading;

  /// Down chevron for dropdown-like fields; right chevron otherwise.
  final bool chevronDown;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final hasValue = value != null;
    final field = Pressable(
      onTap: onTap,
      isButton: false,
      semanticLabel: [
        label,
        value ?? placeholder,
      ].whereType<String>().join(', '),
      child: ExcludeSemantics(
        child: _FieldBox(
          leading: leading,
          trailing: KansoIcon(
            chevronDown ? KansoIcons.chevronDown : KansoIcons.chevronRight,
            color: c.textSecondary,
            size: KansoSizes.iconTiny,
          ),
          child: Text(
            value ?? placeholder ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KansoTypography.bodyRegular.copyWith(
              color: hasValue ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(text: label!, optionalText: optionalText),
        field,
      ],
    );
  }
}
