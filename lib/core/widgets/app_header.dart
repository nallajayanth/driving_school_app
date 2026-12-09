import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/auth_providers.dart';
import '../../l10n/l10n_extension.dart';
import '../theme/app_colors.dart';
import 'language_selector_pill.dart';
import 'motion_widgets.dart';
import 'powerdrive_logo.dart';

/// Reusable top navigation and branding header for the mobile app.
/// Responsive and overflow-protected across all phone widths.
class AppHeader extends ConsumerWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.selectedLanguage,
    this.onLanguageChanged,
    this.onLogout,
    this.onProfileTap,
    this.onLanguageTap,
  });

  final String? selectedLanguage;
  final ValueChanged<String>? onLanguageChanged;
  final VoidCallback? onLogout;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLanguageTap;

  @override
  Size get preferredSize => const Size.fromHeight(58.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.035),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          child: Row(
            children: [
              // Flexible Brand Logo
              Expanded(
                child: Semantics(
                  label: context.l10n.aboutPowerdriveTooltip,
                  button: true,
                  child: InkWell(
                    onTap: () => context.push('/about'),
                    borderRadius: BorderRadius.circular(10),
                    child: const PowerdriveLogo(compact: true),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Language Selector Pill
              LanguageSelectorPill(onTap: onLanguageTap),

              const SizedBox(width: 8),

              // Profile Avatar Button with subtle halo ring
              Tooltip(
                message: context.l10n.myProfileTooltip,
                child: TactileScaleTap(
                  onTap: onProfileTap ?? () => context.push('/profile'),
                  pressedScale: 0.93,
                  child: Material(
                    key: const ValueKey('app_header_avatar_button'),
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onProfileTap ?? () => context.push('/profile'),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 36,
                        height: 36,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.16),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryActionGradient,
                          ),
                          child: Center(
                            child: Text(
                              (user?.name != null && user!.name.isNotEmpty)
                                  ? user.name[0].toUpperCase()
                                  : 'F',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
