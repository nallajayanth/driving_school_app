import '../../../l10n/app_localizations.dart';

/// Supported application languages for Powerdrive Learning.
enum AppLanguage {
  german(
    code: 'DE',
    title: 'Deutsch',
    subtitle: 'Offizieller österreichischer Führerschein-Prüfungsstoff (BMK)',
    flag: '🇦🇹',
    badge: 'Vollständig (100%)',
    hasFullTranslation: true,
  ),
  english(
    code: 'EN',
    title: 'English',
    subtitle:
        'Verified English (GW 1 & 2) + On-device AI translation for remaining questions',
    flag: '🇬🇧',
    badge: 'Verified + On-Device AI',
    hasFullTranslation: false,
  );

  const AppLanguage({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.flag,
    required this.badge,
    required this.hasFullTranslation,
  });

  final String code;
  final String title;
  final String subtitle;
  final String flag;
  final String badge;
  final bool hasFullTranslation;

  String localizedTitle(AppLocalizations l10n) {
    switch (this) {
      case AppLanguage.german:
        return l10n.languageGermanTitle;
      case AppLanguage.english:
        return l10n.languageEnglishTitle;
    }
  }

  String localizedBadge(AppLocalizations l10n) {
    switch (this) {
      case AppLanguage.german:
        return l10n.languageGermanBadge;
      case AppLanguage.english:
        return l10n.languageEnglishBadge;
    }
  }

  String localizedSubtitle(AppLocalizations l10n) {
    switch (this) {
      case AppLanguage.german:
        return l10n.languageGermanSubtitle;
      case AppLanguage.english:
        return l10n.languageEnglishSubtitle;
    }
  }

  static AppLanguage fromCode(String? code) {
    if (code == null) return AppLanguage.german;
    final upper = code.trim().toUpperCase();
    if (upper == 'EN' || upper == 'ENGLISH') {
      return AppLanguage.english;
    }
    return AppLanguage.german;
  }
}
