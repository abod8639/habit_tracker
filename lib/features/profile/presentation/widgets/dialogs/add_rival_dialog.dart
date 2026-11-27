import 'package:flutter/services.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Dialog allowing the user to add a rival or send a friend request by code.
class AddRivalDialog extends StatefulWidget {
  final Future<String?> Function(String friendCode) onAdd;

  const AddRivalDialog({super.key, required this.onAdd});

  /// Shows [AddRivalDialog] and returns `true` when the request succeeded.
  static Future<bool?> show(
    BuildContext context, {
    required Future<String?> Function(String friendCode) onAdd,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AddRivalDialog(onAdd: onAdd),
    );
  }

  @override
  State<AddRivalDialog> createState() => _AddRivalDialogState();
}

class _AddRivalDialogState extends State<AddRivalDialog> {
  final TextEditingController _controller = TextEditingController();
  final ClickThrottler _submitThrottler = ClickThrottler();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _submitThrottler.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    bool shouldResetCooldown = false;
    await _submitThrottler.runAsync(() async {
      if (_isSaving) return;
      final code = _controller.text.trim().toUpperCase();
      if (code.isEmpty) {
        shouldResetCooldown = true;
        if (mounted) {
          setState(() => _errorText = S.of(context).rivalsAddDialogHint);
        }
        return;
      }
      if (mounted) {
        setState(() {
          _isSaving = true;
          _errorText = null;
        });
      }
      final error = await widget.onAdd(code);
      if (!mounted) return;
      if (error == null) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        }
      } else {
        shouldResetCooldown = true;
        setState(() {
          _isSaving = false;
          _errorText = error;
        });
      }
    });
    if (shouldResetCooldown) {
      _submitThrottler.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return Dialog(
      backgroundColor: AppColors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          boxShadow: AppShadows.softCard(isDark: isDark),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.rivalsAddDialogTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              NeumorphicInput(
                controller: _controller,
                hintText: l10n.rivalsAddDialogHint,
                autofocus: true,
                prefixIcon: Icons.qr_code_rounded,
                inputFormatters: [LengthLimitingTextInputFormatter(16)],
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.cancel,
                      isPrimary: false,
                      height: 42,
                      onPressed: _isSaving
                          ? null
                          : () {
                              if (!_isSaving &&
                                  Navigator.of(context).canPop()) {
                                Navigator.of(context).pop(false);
                              }
                            }.throttle(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.rivalsAddButton,
                      height: 42,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
