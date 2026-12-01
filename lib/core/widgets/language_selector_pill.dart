import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/localization/presentation/language_providers.dart';
import '../../features/localization/presentation/language_selection_screen.dart';
import '../../l10n/l10n_extension.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Interactive language badge pill showing the active language flag and code.
///
/// Opens the Language Selection screen by default when tapped so learners can
/// switch between English and German from any screen header or question view.
class LanguageSelectorPill extends ConsumerWidget {
  const LanguageSelectorPill({
    super.key,
    this.onTap,
    this.compact = false,
  });

  final VoidCallback? onTap;
  final bool compact;

  void _openLanguageSelection(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push('/settings/language');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LanguageSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languagePreferenceProvider);
    final borderRadius = BorderRadius.circular(
      compact ? AppConstants.radiusSm : AppConstants.radiusPill,
    );

    return Tooltip(
      message: context.l10n.switchLanguageTooltip,
      child: Material(
        color: AppColors.surfaceVariant,
        borderRadius: borderRadius,
        child: InkWell(
          key: const ValueKey('language_selector_pill'),
          onTap: onTap ?? () => _openLanguageSelection(context),
          borderRadius: borderRadius,
          child: Container(
            height: compact ? 24 : 32,
            padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentLanguage.flag,
                  style: TextStyle(fontSize: compact ? 10 : 13),
                ),
                SizedBox(width: compact ? 3 : 4),
                Text(
                  currentLanguage.code,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 10 : 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
