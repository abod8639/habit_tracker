import 'package:flutter/services.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';

/// Displays the editable Display Name and Bio fields with live character
/// counters inside [ProfileCustomizationSheet].
class CustomizationIdentityFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController bioController;
  final String? nameErrorText;
  final VoidCallback onNameChanged;

  const CustomizationIdentityFields({
    super.key,
    required this.nameController,
    required this.bioController,
    this.nameErrorText,
    required this.onNameChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabeledCounterInput(
          label: l10n.profileEditNameTitle,
          controller: nameController,
          maxLength: 80,
          hintText: l10n.profileEditNameHint,
          prefixIcon: Icons.person_outline_rounded,
          errorText: nameErrorText,
          onChanged: (_) => onNameChanged(),
        ),
        const SizedBox(height: 18),
        _LabeledCounterInput(
          label: l10n.profileBioLabel,
          controller: bioController,
          maxLength: ProfileCustomization.maxBioLength,
          hintText: l10n.profileBioHint,
          prefixIcon: Icons.format_quote_rounded,
        ),
      ],
    );
  }
}

class _LabeledCounterInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLength;
  final String hintText;
  final IconData prefixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const _LabeledCounterInput({
    required this.label,
    required this.controller,
    required this.maxLength,
    required this.hintText,
    required this.prefixIcon,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) => Text(
                '${value.text.length}/$maxLength',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        NeumorphicInput(
          controller: controller,
          hintText: hintText,
          prefixIcon: prefixIcon,
          inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
          onChanged: onChanged,
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
