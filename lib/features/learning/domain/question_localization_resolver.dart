import '../../localization/domain/app_language.dart';
import 'question.dart';

/// Structured outcome of resolving a localized question statement.
class LocalizedQuestionText {
  const LocalizedQuestionText({
    required this.questionText,
    this.secondaryText,
    required this.hasEnglishTranslation,
    required this.showEnglishUnavailableWarning,
    required this.isGermanFallback,
    this.warningMessage,
    this.isMachineTranslated = false,
    this.isOriginalForced = false,
  });

  /// The primary question text to render on screen.
  final String questionText;

  /// Optional secondary reference text (e.g. original German when English is primary).
  final String? secondaryText;

  /// Whether genuine English translation data exists for this question.
  final bool hasEnglishTranslation;

  /// Whether English was requested but genuine English is unavailable.
  final bool showEnglishUnavailableWarning;

  /// Whether German is currently displayed as fallback for an untranslated question.
  final bool isGermanFallback;

  /// Human-readable warning message if English is unavailable.
  final String? warningMessage;

  /// Whether this translation was generated via On-Device ML Kit machine translation.
  final bool isMachineTranslated;

  /// Whether the user explicitly tapped "Show Original" to override the translation.
  final bool isOriginalForced;
}

/// Structured outcome of resolving a localized answer option.
class LocalizedOptionText {
  const LocalizedOptionText({
    required this.optionId,
    required this.text,
    this.secondaryText,
    required this.hasEnglishTranslation,
    this.isMachineTranslated = false,
  });

  /// Original canonical option identifier (e.g. 'A', 'B', 'C', 'D'). Never modified!
  final String optionId;

  /// The primary option text to render on screen.
  final String text;

  /// Optional secondary reference text (e.g. German text when English is displayed).
  final String? secondaryText;

  /// Whether genuine English translation data exists for this option.
  final bool hasEnglishTranslation;

  /// Whether this option text was generated via machine translation.
  final bool isMachineTranslated;
}

/// Centralized and reusable question localization resolver.
///
/// Implements Austrian driving theory catalog translation rules:
/// - Austrian German (DE) is the canonical, legal authority for all BMK questions.
/// - Selected questions (e.g. GW Topics 1 & 2) possess genuine English translations.
/// - Untranslated questions can be translated on-the-fly using Google ML Kit on-device translation.
/// - Untranslated questions without ML Kit translation fallback to German with an explicit warning banner:
///   "English translation unavailable for this question · Showing original German".
/// - Empty strings or duplicates of the German text are strictly rejected as authentic English translations.
class QuestionLocalizationResolver {
  QuestionLocalizationResolver._();

  static const String fallbackWarningMessage =
      'English translation unavailable for this question · Showing original German';

  static const String unverifiedMachineTranslationNotice =
      'On-device automated translation (unverified). The official legal syllabus is Austrian German.';

  /// Validates whether [candidate] constitutes an authentic English translation
  /// rather than missing data, empty whitespace, or an identical German copy.
  static bool isGenuineEnglish(String? candidate, String? germanReference) {
    if (candidate == null) return false;
    final cleanCandidate = candidate.trim();
    if (cleanCandidate.isEmpty) return false;

    if (germanReference != null) {
      final cleanGerman = germanReference.trim();
      if (cleanGerman.isNotEmpty &&
          cleanCandidate.toLowerCase() == cleanGerman.toLowerCase()) {
        return false;
      }
    }

    return true;
  }

  /// Extracts the authoritative Austrian German question text.
  static String resolveGermanQuestionText(Question question) {
    if (question.textDe != null && question.textDe!.trim().isNotEmpty) {
      return question.textDe!.trim();
    }

    if (question.translations != null) {
      final deTrans = question.translations!['de'];
      if (deTrans is Map) {
        final text = (deTrans['questionText'] ?? deTrans['text']) as String?;
        if (text != null && text.trim().isNotEmpty) {
          return text.trim();
        }
      }
    }

    // If text is not an English translation, it is the original German question
    return question.text.trim();
  }

  /// Resolves genuine English question text if present, otherwise returns null.
  static String? resolveEnglishQuestionText(
    Question question,
    String germanText,
  ) {
    // Check explicit textEn field
    if (isGenuineEnglish(question.textEn, germanText)) {
      return question.textEn!.trim();
    }

    // Check translations map
    if (question.translations != null) {
      final enTrans = question.translations!['en'];
      if (enTrans is Map) {
        final text = (enTrans['questionText'] ?? enTrans['text']) as String?;
        if (isGenuineEnglish(text, germanText)) {
          return text!.trim();
        }
      }
    }

    // Check primary text field (in Firestore, translated questions may store English in questionText)
    if (isGenuineEnglish(question.text, germanText)) {
      return question.text.trim();
    }

    return null;
  }

  /// Resolves the localized question statement based on [language] and optional dynamic ML Kit translation.
  static LocalizedQuestionText resolveQuestion({
    required Question question,
    required AppLanguage language,
    String? dynamicTranslatedText,
    bool forceOriginal = false,
  }) {
    final germanText = resolveGermanQuestionText(question);
    final englishText = resolveEnglishQuestionText(question, germanText);
    final hasOfficialEnglish = englishText != null && englishText.isNotEmpty;

    // 1. German requested: Always display authoritative Austrian German
    if (language == AppLanguage.german) {
      return LocalizedQuestionText(
        questionText: germanText,
        secondaryText: null,
        hasEnglishTranslation: hasOfficialEnglish,
        showEnglishUnavailableWarning: false,
        isGermanFallback: false,
        warningMessage: null,
        isMachineTranslated: false,
        isOriginalForced: false,
      );
    }

    // 2. English requested, but user toggled "Show Original (DE)"
    if (forceOriginal) {
      return LocalizedQuestionText(
        questionText: germanText,
        secondaryText: hasOfficialEnglish ? englishText : dynamicTranslatedText,
        hasEnglishTranslation: hasOfficialEnglish || (dynamicTranslatedText != null),
        showEnglishUnavailableWarning: false,
        isGermanFallback: false,
        warningMessage: null,
        isMachineTranslated: false,
        isOriginalForced: true,
      );
    }

    // 3. English requested with official authentic English translation available
    if (hasOfficialEnglish) {
      return LocalizedQuestionText(
        questionText: englishText,
        secondaryText:
            (germanText.isNotEmpty && germanText != englishText)
                ? germanText
                : null,
        hasEnglishTranslation: true,
        showEnglishUnavailableWarning: false,
        isGermanFallback: false,
        warningMessage: null,
        isMachineTranslated: false,
        isOriginalForced: false,
      );
    }

    // 4. English requested and on-device ML Kit dynamic translation is available
    if (dynamicTranslatedText != null && dynamicTranslatedText.trim().isNotEmpty) {
      return LocalizedQuestionText(
        questionText: dynamicTranslatedText.trim(),
        secondaryText: germanText.isNotEmpty ? germanText : null,
        hasEnglishTranslation: true,
        showEnglishUnavailableWarning: false,
        isGermanFallback: false,
        warningMessage: null,
        isMachineTranslated: true,
        isOriginalForced: false,
      );
    }

    // 5. English requested but no translation available -> Fallback to German
    return LocalizedQuestionText(
      questionText: germanText,
      secondaryText: null,
      hasEnglishTranslation: false,
      showEnglishUnavailableWarning: true,
      isGermanFallback: true,
      warningMessage: fallbackWarningMessage,
      isMachineTranslated: false,
      isOriginalForced: false,
    );
  }

  /// Extracts authoritative Austrian German text for an answer option.
  static String resolveGermanOptionText(
    QuestionAnswerOption option, [
    Question? question,
  ]) {
    if (option.textDe != null && option.textDe!.trim().isNotEmpty) {
      return option.textDe!.trim();
    }

    if (question?.translations != null) {
      final deTrans = question!.translations!['de'];
      if (deTrans is Map && deTrans['options'] is List) {
        final optionsList = deTrans['options'] as List;
        for (final opt in optionsList) {
          if (opt is Map &&
              (opt['id'] == option.id ||
                  (option.originalOptionId != null &&
                      opt['originalOptionId'] == option.originalOptionId))) {
            final text = (opt['text'] ?? opt['textDe']) as String?;
            if (text != null && text.trim().isNotEmpty) {
              return text.trim();
            }
          }
        }
      }
    }

    return option.text.trim();
  }

  /// Resolves genuine English text for an answer option if present.
  static String? resolveEnglishOptionText(
    QuestionAnswerOption option,
    String germanOptionText, [
    Question? question,
  ]) {
    // Check explicit textEn field
    if (isGenuineEnglish(option.textEn, germanOptionText)) {
      return option.textEn!.trim();
    }

    // Check translations map on parent question
    if (question?.translations != null) {
      final enTrans = question!.translations!['en'];
      if (enTrans is Map && enTrans['options'] is List) {
        final optionsList = enTrans['options'] as List;
        for (final opt in optionsList) {
          if (opt is Map &&
              (opt['id'] == option.id ||
                  (option.originalOptionId != null &&
                      opt['originalOptionId'] == option.originalOptionId))) {
            final text = (opt['text'] ?? opt['textEn']) as String?;
            if (isGenuineEnglish(text, germanOptionText)) {
              return text!.trim();
            }
          }
        }
      }
    }

    // Check primary option text if distinct from German
    if (isGenuineEnglish(option.text, germanOptionText)) {
      return option.text.trim();
    }

    return null;
  }

  /// Resolves a single answer option's localized text based on [language] and optional dynamic ML Kit translation.
  static LocalizedOptionText resolveOption({
    required QuestionAnswerOption option,
    required AppLanguage language,
    Question? question,
    String? dynamicTranslatedText,
    bool forceOriginal = false,
  }) {
    final germanText = resolveGermanOptionText(option, question);
    final englishText = resolveEnglishOptionText(
      option,
      germanText,
      question,
    );
    final hasOfficialEnglish = englishText != null && englishText.isNotEmpty;

    // 1. German mode: original Austrian German
    if (language == AppLanguage.german) {
      return LocalizedOptionText(
        optionId: option.id,
        text: germanText,
        secondaryText: null,
        hasEnglishTranslation: hasOfficialEnglish,
        isMachineTranslated: false,
      );
    }

    // 2. English requested, but user toggled "Show Original"
    if (forceOriginal) {
      return LocalizedOptionText(
        optionId: option.id,
        text: germanText,
        secondaryText: hasOfficialEnglish ? englishText : dynamicTranslatedText,
        hasEnglishTranslation: hasOfficialEnglish || (dynamicTranslatedText != null),
        isMachineTranslated: false,
      );
    }

    // 3. Official English translation
    if (hasOfficialEnglish) {
      return LocalizedOptionText(
        optionId: option.id,
        text: englishText,
        secondaryText:
            (germanText.isNotEmpty && germanText != englishText)
                ? germanText
                : null,
        hasEnglishTranslation: true,
        isMachineTranslated: false,
      );
    }

    // 4. Dynamic on-device ML Kit translation
    if (dynamicTranslatedText != null && dynamicTranslatedText.trim().isNotEmpty) {
      return LocalizedOptionText(
        optionId: option.id,
        text: dynamicTranslatedText.trim(),
        secondaryText: germanText.isNotEmpty ? germanText : null,
        hasEnglishTranslation: true,
        isMachineTranslated: true,
      );
    }

    // 5. Fallback to German option text
    return LocalizedOptionText(
      optionId: option.id,
      text: germanText,
      secondaryText: null,
      hasEnglishTranslation: false,
      isMachineTranslated: false,
    );
  }

  /// Helper to check if a question has authentic English question translation.
  static bool hasGenuineEnglishTranslation(Question question) {
    final germanText = resolveGermanQuestionText(question);
    final englishText = resolveEnglishQuestionText(question, germanText);
    return englishText != null && englishText.isNotEmpty;
  }
}
