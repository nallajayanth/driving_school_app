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
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: compact ? AppColors.surfaceVariant : AppColors.surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: compact
                ? AppColors.border
                : AppColors.primary.withValues(alpha: 0.22),
            width: 1,
          ),
          boxShadow: compact
              ? null
              : const [
                  BoxShadow(
                    color: Color.fromRGBO(15, 23, 42, 0.06),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            key: const ValueKey('language_selector_pill'),
            onTap: onTap ?? () => _openLanguageSelection(context),
            borderRadius: borderRadius,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 11,
                vertical: compact ? 4 : 7,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    currentLanguage.flag,
                    style: TextStyle(fontSize: compact ? 11 : 14, height: 1.1),
                  ),
                  SizedBox(width: compact ? 3 : 5),
                  Text(
                    currentLanguage.code,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 10.5 : 12.5,
                      height: 1.1,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.primary.withValues(alpha: 0.8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
