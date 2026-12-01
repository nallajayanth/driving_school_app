import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question_localization_resolver.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/question_detail_screen.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Test Fixture A: GW Q464 (Authentic English translation)
  const question464 = Question(
    id: 'AT_GW_464',
    originalQuestionId: '464',
    questionNumber: 464,
    drivingClassId: 'GW',
    topicId: 1,
    topic: 'Verkehrszeichen',
    subTopic: 'Gefahrenzeichen',
    classification: 'Hauptfrage',
    points: 3,
    selectionMode: QuestionSelectionMode.multiple,
    text: 'What does this sign indicate?',
    textDe: 'Was zeigt dieses Zeichen an?',
    textEn: 'What does this sign indicate?',
    options: [
      QuestionAnswerOption(
        id: 'A',
        originalOptionId: 'a-1383',
        text: 'It announces a pedestrian zone',
        textDe: 'Es kündigt eine Fußgängerzone an',
        textEn: 'It announces a pedestrian zone',
      ),
      QuestionAnswerOption(
        id: 'B',
        originalOptionId: 'a-1384',
        text: 'It indicates an encounter zone',
        textDe: 'Es zeigt eine Begegnungszone an',
        textEn: 'It indicates an encounter zone',
      ),
      QuestionAnswerOption(
        id: 'C',
        originalOptionId: 'a-1382',
        text: 'It announces a cyclist crossing',
        textDe: 'Es kündigt eine Radfahrerüberfahrt an',
        textEn: 'It announces a cyclist crossing',
      ),
      QuestionAnswerOption(
        id: 'D',
        originalOptionId: 'a-1381',
        text: 'It announces a pedestrian crossing',
        textDe: 'Es kündigt einen Schutzweg an',
        textEn: 'It announces a pedestrian crossing',
      ),
    ],
  );

  // Test Fixture B: Q1034 (German-only question, Category B)
  const question1034 = Question(
    id: 'AT_B_1034',
    originalQuestionId: '734',
    questionNumber: 1034,
    drivingClassId: 'B',
    topicId: 50,
    topic: 'Rechtsvorschriften',
    subTopic: 'B - Rechtsvorschriften',
    classification: 'Hauptfrage',
    points: 3,
    selectionMode: QuestionSelectionMode.multiple,
    text: 'Welches Licht dürfen Sie ab dieser Ortstafel verwenden?',
    textDe: 'Welches Licht dürfen Sie ab dieser Ortstafel verwenden?',
    textEn: 'Welches Licht dürfen Sie ab dieser Ortstafel verwenden?',
    options: [
      QuestionAnswerOption(
        id: 'A',
        originalOptionId: '2934',
        text: 'Das Tagfahrlicht',
        textDe: 'Das Tagfahrlicht',
        textEn: 'Das Tagfahrlicht',
      ),
      QuestionAnswerOption(
        id: 'B',
        originalOptionId: '2933',
        text: 'Das Abblendlicht',
        textDe: 'Das Abblendlicht',
        textEn: 'Das Abblendlicht',
      ),
      QuestionAnswerOption(
        id: 'C',
        originalOptionId: '2936',
        text: 'Das Nebellicht',
        textDe: 'Das Nebellicht',
        textEn: 'Das Nebellicht',
      ),
      QuestionAnswerOption(
        id: 'D',
        originalOptionId: '2935',
        text: 'Das Fernlicht',
        textDe: 'Das Fernlicht',
        textEn: 'Das Fernlicht',
      ),
    ],
  );

  // Test Fixture C: Question with empty English string
  const emptyEnQuestion = Question(
    id: 'AT_GW_9991',
    questionNumber: 9991,
    drivingClassId: 'GW',
    text: 'Originale deutsche Frage mit leerem EN',
    textDe: 'Originale deutsche Frage mit leerem EN',
    textEn: '   ',
    options: [
      QuestionAnswerOption(
        id: 'A',
        text: 'Option Eins',
        textDe: 'Option Eins',
        textEn: '',
      ),
    ],
  );

  // Test Fixture D: Partially translated options question
  const partialOptionQuestion = Question(
    id: 'AT_GW_9992',
    questionNumber: 9992,
    drivingClassId: 'GW',
    text: 'Question with partial option translation',
    textDe: 'Frage mit teilweise übersetzten Optionen',
    textEn: 'Question with partial option translation',
    options: [
      QuestionAnswerOption(
        id: 'A',
        text: 'Option A English',
        textDe: 'Option A Deutsch',
        textEn: 'Option A English',
      ),
      QuestionAnswerOption(
        id: 'B',
        text: 'Option B nur Deutsch',
        textDe: 'Option B nur Deutsch',
        textEn: 'Option B nur Deutsch', // Identical to German
      ),
    ],
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('QuestionLocalizationResolver Unit Tests', () {
    test('1. English selected + translated question (GW Q464) resolves to authentic English', () {
      final res = QuestionLocalizationResolver.resolveQuestion(
        question: question464,
        language: AppLanguage.english,
      );

      expect(res.questionText, 'What does this sign indicate?');
      expect(res.secondaryText, 'Was zeigt dieses Zeichen an?');
      expect(res.hasEnglishTranslation, isTrue);
      expect(res.showEnglishUnavailableWarning, isFalse);
      expect(res.isGermanFallback, isFalse);

      final optA = QuestionLocalizationResolver.resolveOption(
        option: question464.options[0],
        language: AppLanguage.english,
        question: question464,
      );
      expect(optA.optionId, 'A');
      expect(optA.text, 'It announces a pedestrian zone');
      expect(optA.secondaryText, 'Es kündigt eine Fußgängerzone an');
      expect(optA.hasEnglishTranslation, isTrue);
    });

    test('2. German selected + translated question (GW Q464) resolves to German text and options', () {
      final res = QuestionLocalizationResolver.resolveQuestion(
        question: question464,
        language: AppLanguage.german,
      );

      expect(res.questionText, 'Was zeigt dieses Zeichen an?');
      expect(res.secondaryText, isNull);
      expect(res.showEnglishUnavailableWarning, isFalse);
      expect(res.isGermanFallback, isFalse);

      final optA = QuestionLocalizationResolver.resolveOption(
        option: question464.options[0],
        language: AppLanguage.german,
        question: question464,
      );
      expect(optA.optionId, 'A');
      expect(optA.text, 'Es kündigt eine Fußgängerzone an');
      expect(optA.secondaryText, isNull);
    });

    test('3. English selected + German-only question (Q1034) retains German and displays warning', () {
      final res = QuestionLocalizationResolver.resolveQuestion(
        question: question1034,
        language: AppLanguage.english,
      );

      expect(res.questionText, 'Welches Licht dürfen Sie ab dieser Ortstafel verwenden?');
      expect(res.hasEnglishTranslation, isFalse);
      expect(res.showEnglishUnavailableWarning, isTrue);
      expect(res.isGermanFallback, isTrue);
      expect(
        res.warningMessage,
        'English translation unavailable for this question · Showing original German',
      );

      final optA = QuestionLocalizationResolver.resolveOption(
        option: question1034.options[0],
        language: AppLanguage.english,
        question: question1034,
      );
      expect(optA.optionId, 'A');
      expect(optA.text, 'Das Tagfahrlicht');
      expect(optA.hasEnglishTranslation, isFalse);
    });

    test('4. Empty English translation falls back to German with warning', () {
      final res = QuestionLocalizationResolver.resolveQuestion(
        question: emptyEnQuestion,
        language: AppLanguage.english,
      );

      expect(res.questionText, 'Originale deutsche Frage mit leerem EN');
      expect(res.hasEnglishTranslation, isFalse);
      expect(res.showEnglishUnavailableWarning, isTrue);
      expect(res.isGermanFallback, isTrue);
    });

    test('5. English text identical to German text is rejected as fake translation', () {
      expect(
        QuestionLocalizationResolver.isGenuineEnglish(
          'Welches Licht dürfen Sie verwenden?',
          'Welches Licht dürfen Sie verwenden?',
        ),
        isFalse,
      );

      expect(
        QuestionLocalizationResolver.isGenuineEnglish(
          'welches licht dürfen sie verwenden?',
          'WELCHES LICHT DÜRFEN SIE VERWENDEN?',
        ),
        isFalse,
      );
    });

    test('6. Partially translated answer options are resolved independently', () {
      final optA = QuestionLocalizationResolver.resolveOption(
        option: partialOptionQuestion.options[0],
        language: AppLanguage.english,
        question: partialOptionQuestion,
      );
      expect(optA.optionId, 'A');
      expect(optA.text, 'Option A English');
      expect(optA.hasEnglishTranslation, isTrue);

      final optB = QuestionLocalizationResolver.resolveOption(
        option: partialOptionQuestion.options[1],
        language: AppLanguage.english,
        question: partialOptionQuestion,
      );
      expect(optB.optionId, 'B');
      expect(optB.text, 'Option B nur Deutsch');
      expect(optB.hasEnglishTranslation, isFalse);
    });

    test('7. Canonical option IDs are strictly preserved across German and English', () {
      for (final option in question464.options) {
        final deOpt = QuestionLocalizationResolver.resolveOption(
          option: option,
          language: AppLanguage.german,
          question: question464,
        );
        final enOpt = QuestionLocalizationResolver.resolveOption(
          option: option,
          language: AppLanguage.english,
          question: question464,
        );

        expect(deOpt.optionId, option.id);
        expect(enOpt.optionId, option.id);
      }
    });
  });

  group('Reactive UI & Screen Widget Tests', () {
    testWidgets('8. QuestionDetailScreen renders authentic English question and options when EN selected', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() => FakeLanguageNotifier(AppLanguage.english)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: question464,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check English question statement
      expect(find.text('What does this sign indicate?'), findsOneWidget);

      // Check English options
      expect(find.text('It announces a pedestrian zone'), findsOneWidget);
      expect(find.text('It indicates an encounter zone'), findsOneWidget);
      expect(find.text('It announces a cyclist crossing'), findsOneWidget);
      expect(find.text('It announces a pedestrian crossing'), findsOneWidget);

      // Check German secondary reference text is present
      expect(find.text('Was zeigt dieses Zeichen an?'), findsOneWidget);

      // Check fallback warning is NOT shown
      expect(
        find.textContaining('English translation unavailable'),
        findsNothing,
      );
    });

    testWidgets('9. QuestionDetailScreen renders German text and options with no warning when DE selected', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() => FakeLanguageNotifier(AppLanguage.german)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: question464,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check German question statement is primary
      expect(find.text('Was zeigt dieses Zeichen an?'), findsOneWidget);

      // Check German options are primary
      expect(find.text('Es kündigt eine Fußgängerzone an'), findsOneWidget);
      expect(find.text('Es zeigt eine Begegnungszone an'), findsOneWidget);

      // English statement should not be rendered
      expect(find.text('What does this sign indicate?'), findsNothing);

      // Warning should not be displayed
      expect(
        find.textContaining('English translation unavailable'),
        findsNothing,
      );
    });

    testWidgets('10. QuestionDetailScreen renders German fallback and warning banner on untranslated question (Q1034)', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() => FakeLanguageNotifier(AppLanguage.english)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 1034,
              questionId: 'AT_B_1034',
              initialQuestion: question1034,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check German question statement
      expect(
        find.text('Welches Licht dürfen Sie ab dieser Ortstafel verwenden?'),
        findsOneWidget,
      );

      // Check German options
      expect(find.text('Das Tagfahrlicht'), findsOneWidget);
      expect(find.text('Das Abblendlicht'), findsOneWidget);

      // Warning banner MUST be displayed
      expect(
        find.textContaining('English translation unavailable for this question · Showing original German'),
        findsOneWidget,
      );
    });

    testWidgets('11. Immediate language switching without restarting updates QuestionDetailScreen reactively', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          languagePreferenceProvider.overrideWith(() => DynamicLanguageNotifier(AppLanguage.german)),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: QuestionDetailScreen(
              questionNumber: 464,
              questionId: 'AT_GW_464',
              initialQuestion: question464,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Starts in German
      expect(find.text('Was zeigt dieses Zeichen an?'), findsOneWidget);
      expect(find.text('What does this sign indicate?'), findsNothing);

      // Switch language to English dynamically
      container.read(languagePreferenceProvider.notifier).setLanguage(AppLanguage.english);
      await tester.pumpAndSettle();

      // Rebuilds immediately with English
      expect(find.text('What does this sign indicate?'), findsOneWidget);
      expect(find.text('It announces a pedestrian zone'), findsOneWidget);

      // Switch back to German
      container.read(languagePreferenceProvider.notifier).setLanguage(AppLanguage.german);
      await tester.pumpAndSettle();

      // Rebuilds immediately with German
      expect(find.text('Was zeigt dieses Zeichen an?'), findsOneWidget);
      expect(find.text('Es kündigt eine Fußgängerzone an'), findsOneWidget);
    });
  });
}

class FakeLanguageNotifier extends LanguagePreferenceNotifier {
  FakeLanguageNotifier(this._initial);
  final AppLanguage _initial;

  @override
  AppLanguage build() => _initial;
}

class DynamicLanguageNotifier extends LanguagePreferenceNotifier {
  DynamicLanguageNotifier(this._initial);
  final AppLanguage _initial;

  @override
  AppLanguage build() => _initial;

  @override
  Future<void> setLanguage(AppLanguage language) async {
    state = language;
  }
}
