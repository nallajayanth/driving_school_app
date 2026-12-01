import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n_extension.dart';

enum LegalDocumentType { privacy, terms }

/// In-app viewer for official Privacy Policy and Terms of Service documents.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.documentType});

  final LegalDocumentType documentType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPrivacy = documentType == LegalDocumentType.privacy;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPrivacy ? l10n.legalPrivacyTitle : l10n.legalTermsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            AppCard(
              backgroundColor: AppColors.primarySubtle,
              borderColor: AppColors.primary.withValues(alpha: 0.3),
              child: Row(
                children: [
                  Icon(
                    isPrivacy ? Icons.shield_outlined : Icons.gavel_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPrivacy
                              ? l10n.legalPrivacyHeader
                              : l10n.legalTermsHeader,
                          style: AppTextStyles.h3.copyWith(
                            fontSize: 16,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.legalUpdatedDate,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            if (isPrivacy)
              ..._buildPrivacyContent(l10n)
            else
              ..._buildTermsContent(l10n),

            const SizedBox(height: AppConstants.spacing2xl),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPrivacyContent(AppLocalizations l10n) {
    return [
      _buildSection(l10n.legalPrivacySec1Title, l10n.legalPrivacySec1Body),
      _buildSection(l10n.legalPrivacySec2Title, l10n.legalPrivacySec2Body),
      _buildSection(l10n.legalPrivacySec3Title, l10n.legalPrivacySec3Body),
      _buildSection(l10n.legalPrivacySec4Title, l10n.legalPrivacySec4Body),
      _buildSection(l10n.legalPrivacySec5Title, l10n.legalPrivacySec5Body),
    ];
  }

  List<Widget> _buildTermsContent(AppLocalizations l10n) {
    return [
      _buildSection(l10n.legalTermsSec1Title, l10n.legalTermsSec1Body),
      _buildSection(l10n.legalTermsSec2Title, l10n.legalTermsSec2Body),
      _buildSection(l10n.legalTermsSec3Title, l10n.legalTermsSec3Body),
      _buildSection(l10n.legalTermsSec4Title, l10n.legalTermsSec4Body),
      _buildSection(l10n.legalTermsSec5Title, l10n.legalTermsSec5Body),
    ];
  }

  Widget _buildSection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingBase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.h3.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.5,
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
