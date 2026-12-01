import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question_localization_resolver.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/question_detail_screen.dart';
import 'package:driving_school_mobile_app/features/localization/data/on_device_translation_service.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/translation_providers.dart';

/// Fake in-memory translation service for reliable automated unit and widget testing.
class FakeTranslationService implements ITranslationService {
  final Map<String, String> translations = {
    'Wie werden Sie sich hier verhalten?': 'How will you behave here?',
    'Bis zu den Personen fahre ich auf Gefahrensicht': 'I drive on danger sight up to the people',
    'Nach den Personen fahre ich auf ganze Sicht': 'After the people I drive on full sight',
    'Ich muss hier anhalten': 'I must stop here',
    'Welches Licht dürfen Sie ab dieser Ortstafel verwenden?': 'Which light may you use from this town sign?',
    'Das Tagfahrlicht': 'The daytime running light',
    'Das Abblendlicht': 'The low beam headlight',
    'Das Nebellicht': 'The fog light',
  };

  int callCount = 0;

  @override
  Future<bool> isModelDownloaded(TranslateLanguage language) async => true;

  @override
  Future<bool> downloadModel(TranslateLanguage language, {bool isWifiRequired = false}) async => true;

  @override
  Future<String?> translateText(
    String text, {
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    callCount++;
    return translations[text] ?? 'Translated: $text';
  }

  @override
  Future<QuestionTranslationBundle?> translateQuestion({
    required Question question,
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    final qText = question.textDe ?? question.text;
    final translatedQ = await translateText(qText, from: from, to: to);

    final Map<String, String> translatedOpts = {};
    for (final opt in question.options) {
      final optText = opt.textDe ?? opt.text;
      translatedOpts[opt.id] = (await translateText(optText, from: from, to: to)) ?? optText;
    }

    return QuestionTranslationBundle(
      questionId: question.id,
      questionText: translatedQ ?? qText,
      options: translatedOpts,
      isMachineTranslated: true,
    );
  }

  @override
  void dispose() {}
}

class _FakeEnglishNotifier extends LanguagePreferenceNotifier {
  @override
  AppLanguage build() => AppLanguage.english;
}

void main() {
  group('On-Device Machine Translation & QuestionLocalizationResolver Tests', () {
    late Question untranslatedQuestion;
    late Question verifiedEnglishQuestion;

    setUp(() {
      untranslatedQuestion = const Question(
        id: 'AT_GW_1',
        questionNumber: 1,
        drivingClassId: 'GW',
        text: 'Wie werden Sie sich hier verhalten?',
        textDe: 'Wie werden Sie sich hier verhalten?',
        textEn: null, // German-only
        options: [
          QuestionAnswerOption(
            id: 'A',
            text: 'Bis zu den Personen fahre ich auf Gefahrensicht',
            textDe: 'Bis zu den Personen fahre ich auf Gefahrensicht',
          ),
          QuestionAnswerOption(
            id: 'B',
            text: 'Nach den Personen fahre ich auf ganze Sicht',
            textDe: 'Nach den Personen fahre ich auf ganze Sicht',
          ),
        ],
      );

      verifiedEnglishQuestion = const Question(
        id: 'AT_GW_464',
        questionNumber: 464,
        drivingClassId: 'GW',
        text: 'What does this sign indicate?',
        textDe: 'Was zeigt dieses Zeichen an?',
        textEn: 'What does this sign indicate?',
        options: [
          QuestionAnswerOption(
            id: 'A',
            text: 'It announces a pedestrian zone',
            textDe: 'Es kündigt eine Fußgängerzone an',
            textEn: 'It announces a pedestrian zone',
          ),
          QuestionAnswerOption(
            id: 'B',
            text: 'It indicates an encounter zone',
            textDe: 'Es zeigt eine Begegnungszone an',
            textEn: 'It indicates an encounter zone',
          ),
        ],
      );
    });

    test('German requested always returns authentic German regardless of machine translation', () {
      final resolved = QuestionLocalizationResolver.resolveQuestion(
        question: untranslatedQuestion,
        language: AppLanguage.german,
        dynamicTranslatedText: 'How will you behave here?',
      );

      expect(resolved.questionText, 'Wie werden Sie sich hier verhalten?');
      expect(resolved.isMachineTranslated, isFalse);
      expect(resolved.isGermanFallback, isFalse);
      expect(resolved.showEnglishUnavailableWarning, isFalse);
    });

    test('English requested with official translation uses official text, not machine translation', () {
      final resolved = QuestionLocalizationResolver.resolveQuestion(
        question: verifiedEnglishQuestion,
        language: AppLanguage.english,
        dynamicTranslatedText: 'A different machine translated text',
      );

      expect(resolved.questionText, 'What does this sign indicate?');
      expect(resolved.isMachineTranslated, isFalse);
      expect(resolved.secondaryText, 'Was zeigt dieses Zeichen an?');
    });

    test('English requested with on-device ML Kit translation returns translated text and unverified flag', () {
      final resolved = QuestionLocalizationResolver.resolveQuestion(
        question: untranslatedQuestion,
        language: AppLanguage.english,
        dynamicTranslatedText: 'How will you behave here?',
      );

      expect(resolved.questionText, 'How will you behave here?');
      expect(resolved.secondaryText, 'Wie werden Sie sich hier verhalten?');
      expect(resolved.isMachineTranslated, isTrue);
      expect(resolved.isOriginalForced, isFalse);
      expect(resolved.showEnglishUnavailableWarning, isFalse);
    });

    test('User can force original German text via toggle override', () {
      final resolved = QuestionLocalizationResolver.resolveQuestion(
        question: untranslatedQuestion,
        language: AppLanguage.english,
        dynamicTranslatedText: 'How will you behave here?',
        forceOriginal: true,
      );

      expect(resolved.questionText, 'Wie werden Sie sich hier verhalten?');
      expect(resolved.secondaryText, 'How will you behave here?');
      expect(resolved.isOriginalForced, isTrue);
      expect(resolved.isMachineTranslated, isFalse);
    });

    test('Option localization resolves ML Kit translation while strictly preserving canonical optionId', () {
      final optionA = untranslatedQuestion.options[0];

      final resolvedOpt = QuestionLocalizationResolver.resolveOption(
        option: optionA,
        language: AppLanguage.english,
        question: untranslatedQuestion,
        dynamicTranslatedText: 'I drive on danger sight up to the people',
      );

      expect(resolvedOpt.optionId, 'A'); // Preserved!
      expect(resolvedOpt.text, 'I drive on danger sight up to the people');
      expect(resolvedOpt.secondaryText, 'Bis zu den Personen fahre ich auf Gefahrensicht');
      expect(resolvedOpt.isMachineTranslated, isTrue);
    });

    test('Option localization with forceOriginal shows German text and preserved optionId', () {
      final optionA = untranslatedQuestion.options[0];

      final resolvedOpt = QuestionLocalizationResolver.resolveOption(
        option: optionA,
        language: AppLanguage.english,
        question: untranslatedQuestion,
        dynamicTranslatedText: 'I drive on danger sight up to the people',
        forceOriginal: true,
      );

      expect(resolvedOpt.optionId, 'A');
      expect(resolvedOpt.text, 'Bis zu den Personen fahre ich auf Gefahrensicht');
      expect(resolvedOpt.isMachineTranslated, isFalse);
    });

    test('FakeTranslationService bundles question and options correctly', () async {
      final fakeService = FakeTranslationService();
      final bundle = await fakeService.translateQuestion(
        question: untranslatedQuestion,
        from: TranslateLanguage.german,
        to: TranslateLanguage.english,
      );

      expect(bundle, isNotNull);
      expect(bundle!.questionText, 'How will you behave here?');
      expect(bundle.options['A'], 'I drive on danger sight up to the people');
      expect(bundle.options['B'], 'After the people I drive on full sight');
      expect(bundle.isMachineTranslated, isTrue);
    });

    test('OnDeviceTranslationService handles platform errors gracefully and does not hang', () async {
      final service = OnDeviceTranslationService();
      final result = await service.translateQuestion(
        question: untranslatedQuestion,
        from: TranslateLanguage.german,
        to: TranslateLanguage.english,
      );
      // In unit test environment without native Android/iOS ML Kit runtime, should return null safely
      expect(result, isNull);
    });
  });

  group('QuestionDetailScreen Dynamic Translation Widget Tests', () {
    late Question testQuestion;
    late FakeTranslationService fakeTranslationService;

    setUp(() {
      testQuestion = const Question(
        id: 'AT_GW_1',
        questionNumber: 1,
        drivingClassId: 'GW',
        text: 'Wie werden Sie sich hier verhalten?',
        textDe: 'Wie werden Sie sich hier verhalten?',
        options: [
          QuestionAnswerOption(
            id: 'A',
            text: 'Bis zu den Personen fahre ich auf Gefahrensicht',
            textDe: 'Bis zu den Personen fahre ich auf Gefahrensicht',
          ),
          QuestionAnswerOption(
            id: 'B',
            text: 'Nach den Personen fahre ich auf ganze Sicht',
            textDe: 'Nach den Personen fahre ich auf ganze Sicht',
          ),
        ],
      );
      fakeTranslationService = FakeTranslationService();
    });

    testWidgets('Renders on-device translated question and allows toggling to original German', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() => _FakeEnglishNotifier()),
          translationServiceProvider.overrideWithValue(fakeTranslationService),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 1,
              questionId: 'AT_GW_1',
              initialQuestion: testQuestion,
            ),
          ),
        ),
      );

      // Initial pump
      await tester.pump();
      // Allow future to complete and settle UI
      await tester.pumpAndSettle();

      // Verify translated English question text is rendered
      expect(find.text('How will you behave here?'), findsOneWidget);

      // Verify AI Translation badge is visible
      expect(find.text('AI Translation'), findsOneWidget);

      // Verify the toggle button "Show Original (DE)" is rendered
      expect(find.text('Show Original (DE)'), findsOneWidget);

      // Verify translated options are rendered
      expect(find.text('I drive on danger sight up to the people'), findsOneWidget);

      // Tap "Show Original (DE)" button
      await tester.tap(find.byKey(const Key('toggle_translation_button')));
      await tester.pumpAndSettle();

      // Verify question switched to original Austrian German!
      expect(find.text('Wie werden Sie sich hier verhalten?'), findsOneWidget);
      // Toggle button should now offer "Show Translation (EN)"
      expect(find.text('Show Translation (EN)'), findsOneWidget);

      // Tap "Show Translation (EN)" button
      await tester.tap(find.byKey(const Key('toggle_translation_button')));
      await tester.pumpAndSettle();

      // Verify switched back to English translation
      expect(find.text('How will you behave here?'), findsOneWidget);
      expect(find.text('Show Original (DE)'), findsOneWidget);
    });
  });
}
