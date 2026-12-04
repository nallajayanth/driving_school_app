import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driving_school_mobile_app/features/learning/data/learning_repository.dart';
import 'package:driving_school_mobile_app/features/learning/domain/driving_class.dart';
import 'package:driving_school_mobile_app/features/learning/domain/learning_unit.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question_check_result.dart';
import 'package:driving_school_mobile_app/features/learning/domain/topic_localization_resolver.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_providers.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/learning_screen.dart';
import 'package:driving_school_mobile_app/features/learning/presentation/widgets/learning_unit_card.dart';
import 'package:driving_school_mobile_app/features/localization/domain/app_language.dart';
import 'package:driving_school_mobile_app/features/localization/presentation/language_providers.dart';
import 'package:driving_school_mobile_app/features/progress/domain/question_bookmark.dart';
import 'package:driving_school_mobile_app/features/progress/domain/student_learning_summary.dart';
import 'package:driving_school_mobile_app/features/progress/domain/student_question_progress.dart';
import 'package:driving_school_mobile_app/features/progress/presentation/progress_providers.dart';
import 'package:driving_school_mobile_app/features/progress/presentation/progress_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

class _FixedLanguageNotifier extends LanguagePreferenceNotifier {
  _FixedLanguageNotifier(this.language);
  final AppLanguage language;

  @override
  AppLanguage build() => language;
}

class _FakeAustrianLearningRepository implements LearningRepository {
  static const _classes = [
    DrivingClass(
      id: 'class_gw',
      code: 'GW',
      name: 'GW',
      preliminaryExamQuestionsCount: 40,
      description: 'General Knowledge',
    ),
    DrivingClass(
      id: 'class_b',
      code: 'B',
      name: 'B',
      preliminaryExamQuestionsCount: 40,
      description: 'Class B',
    ),
  ];

  static const _units = [
    LearningUnit(
      id: 'unit_gw_1',
      topicId: 1,
      drivingClassId: 'GW',
      categoryName: 'Verkehrszeichen',
      title: 'Gefahrenzeichen',
      totalQuestions: 78,
      examReadyCount: 1,
      box0Count: 77,
      box1Count: 0,
      box2Count: 0,
      box3Count: 1,
      readinessPercentage: 1.3,
      phaseLabel: 'In progress',
      phaseIcon: '📈',
    ),
    LearningUnit(
      id: 'unit_gw_2',
      topicId: 2,
      drivingClassId: 'GW',
      categoryName: 'Verkehrszeichen',
      title: 'Verbotszeichen',
      totalQuestions: 93,
      examReadyCount: 0,
      box0Count: 93,
      box1Count: 0,
      box2Count: 0,
      box3Count: 0,
      readinessPercentage: 0.0,
      phaseLabel: 'Start-up phase',
      phaseIcon: '🚦',
    ),
    LearningUnit(
      id: 'unit_gw_10',
      topicId: 10,
      drivingClassId: 'GW',
      categoryName: 'Geschwindigkeit',
      title: 'Wahl der Fahrgeschwindigkeit',
      totalQuestions: 44,
      examReadyCount: 0,
      box0Count: 44,
      box1Count: 0,
      box2Count: 0,
      box3Count: 0,
      readinessPercentage: 0.0,
      phaseLabel: 'Start-up phase',
      phaseIcon: '🚦',
    ),
  ];

  static const _questions = [
    Question(
      id: 'AT_GW_001',
      questionNumber: 1,
      drivingClassId: 'GW',
      topicId: 1,
      topic: 'Verkehrszeichen',
      subTopic: 'Gefahrenzeichen',
      text: 'Danger sign question',
      textDe: 'Gefahrenzeichen Frage',
      textEn: 'Danger sign question',
    ),
    Question(
      id: 'AT_GW_079',
      questionNumber: 79,
      drivingClassId: 'GW',
      topicId: 2,
      topic: 'Verkehrszeichen',
      subTopic: 'Verbotszeichen',
      text: 'Prohibitory sign question',
      textDe: 'Verbotszeichen Frage',
      textEn: 'Prohibitory sign question',
    ),
  ];

  @override
  Future<List<DrivingClass>> getDrivingClasses() async => _classes;

  @override
  Future<List<LearningUnit>> getLearningUnits({String? drivingClassId}) async =>
      _units;

  @override
  Future<List<Question>> getQuestions({String? drivingClassId}) async =>
      _questions;

  @override
  Future<Question?> getQuestionByNumber(
    int questionNumber, {
    String? drivingClassId,
  }) async =>
      _questions.where((q) => q.questionNumber == questionNumber).firstOrNull;

  @override
  Future<Question?> getQuestionById(String id) async =>
      _questions.where((q) => q.id == id).firstOrNull;

  @override
  Future<List<LearningUnit>> searchLearningUnits(String query) async => _units;

  @override
  Future<QuestionCheckResult> checkQuestionAnswer({
    required String questionId,
    required List<String> selectedOptionIds,
  }) async => const QuestionCheckResult(
    questionId: 'AT_GW_001',
    isCorrect: true,
    correctOptionIds: ['A'],
  );
}

void main() {
  group('Austrian Topic & Progress Localization', () {
    test('TopicLocalizationResolver translates all 22 official BMK topics and classifications', () {
      expect(TopicLocalizationResolver.topicsById.length, 22);

      // Distinct subtopics under Verkehrszeichen (1–4)
      expect(
        TopicLocalizationResolver.resolveSubTopic(
          'Gefahrenzeichen',
          topicId: 1,
          language: AppLanguage.english,
        ),
        'Danger Warning Signs',
      );
      expect(
        TopicLocalizationResolver.resolveSubTopic(
          'Verbotszeichen',
          topicId: 2,
          language: AppLanguage.english,
        ),
        'Prohibitory Signs',
      );
      expect(
        TopicLocalizationResolver.resolveSubTopic(
          'Gebotszeichen, Vorrangzeichen',
          topicId: 3,
          language: AppLanguage.english,
        ),
        'Mandatory and Priority Signs',
      );
      expect(
        TopicLocalizationResolver.resolveSubTopic(
          'Hinweiszeichen',
          topicId: 4,
          language: AppLanguage.english,
        ),
        'Information Signs',
      );

      // Categories shown on Progress screen
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Beförderung & Ladung',
          language: AppLanguage.english,
        ),
        'Transport & Cargo',
      );
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Eisenbahnkreuzungen',
          language: AppLanguage.english,
        ),
        'Level Crossings',
      );
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Geschwindigkeit',
          language: AppLanguage.english,
        ),
        'Driving Speed',
      );
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Geschwindigkeit & Sicht',
          language: AppLanguage.english,
        ),
        'Speed & Visibility',
      );
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Vorrang',
          language: AppLanguage.english,
        ),
        'Right of Way',
      );

      // German preserves official syllabus labels
      expect(
        TopicLocalizationResolver.resolveTopicName(
          'Verkehrszeichen',
          language: AppLanguage.german,
        ),
        'Verkehrszeichen',
      );

      // Classifications
      expect(
        TopicLocalizationResolver.resolveClassification(
          'Hauptfrage',
          language: AppLanguage.english,
        ),
        'Main Question',
      );
      expect(
        TopicLocalizationResolver.resolveClassification(
          'Zusatzfrage',
          language: AppLanguage.english,
        ),
        'Additional Question',
      );

      // Subtopic inference without topicId
      expect(
        TopicLocalizationResolver.inferTopicId(subTopic: 'Gefahrenzeichen'),
        1,
      );
      expect(
        TopicLocalizationResolver.inferTopicId(subTopic: 'Verbotszeichen'),
        2,
      );
    });

    testWidgets(
      'LearningScreen Topics tab shows translated distinct subtopics, groups shared categories, and filters by topicId',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(420, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              languagePreferenceProvider.overrideWith(
                () => _FixedLanguageNotifier(AppLanguage.english),
              ),
              learningRepositoryProvider.overrideWithValue(
                _FakeAustrianLearningRepository(),
              ),
              bookmarksListProvider.overrideWith(
                (ref) => Stream.value(const <QuestionBookmark>[]),
              ),
              resumeLearningStateProvider.overrideWith(
                (ref) => Stream.value(null),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              home: const Scaffold(body: LearningScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Consecutive Traffic Signs units share ONE folder header instead of duplicating
        expect(find.text('Traffic Signs'), findsOneWidget);
        expect(find.text('Danger Warning Signs'), findsOneWidget);
        expect(find.text('Prohibitory Signs'), findsOneWidget);
        expect(find.text('Driving Speed'), findsOneWidget);
        expect(find.text('Choice of Driving Speed'), findsOneWidget);
        expect(find.text('1 / 78 Exam-ready'), findsOneWidget);
        expect(find.textContaining('In progress'), findsOneWidget);

        // No untranslated German category headers leak into Topics tab
        expect(find.text('Verkehrszeichen'), findsNothing);
        expect(find.text('Gefahrenzeichen'), findsNothing);
        expect(find.text('Verbotszeichen'), findsNothing);

        // Tapping Prohibitory Signs filters strictly to Topic 2 questions
        await tester.tap(find.text('Prohibitory Signs'));
        await tester.pumpAndSettle();

        expect(
          find.text('Filtered by topic: Prohibitory Signs'),
          findsOneWidget,
        );
        expect(find.text('#79: Prohibitory sign question'), findsOneWidget);
        expect(find.text('#1: Danger sign question'), findsNothing);
      },
    );

    testWidgets(
      'LearningUnitCard respects language switching between English and German',
      (tester) async {
        const unit = LearningUnit(
          id: 'unit_gw_1',
          topicId: 1,
          drivingClassId: 'GW',
          categoryName: 'Verkehrszeichen',
          title: 'Gefahrenzeichen',
          totalQuestions: 78,
          examReadyCount: 0,
          box0Count: 78,
          box1Count: 0,
          box2Count: 0,
          box3Count: 0,
          readinessPercentage: 0.0,
          phaseLabel: 'Start-up phase',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              languagePreferenceProvider.overrideWith(
                () => _FixedLanguageNotifier(AppLanguage.german),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('de'),
              home: Scaffold(body: LearningUnitCard(unit: unit)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Verkehrszeichen'), findsOneWidget);
        expect(find.text('Gefahrenzeichen'), findsOneWidget);
        expect(find.textContaining('Startphase'), findsOneWidget);
      },
    );

    testWidgets(
      'ProgressScreen live view translates Topic-wise Progress and Recent Activity to English',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(420, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final liveSummary = StudentLearningSummary(
          totalAvailableQuestions: 1415,
          gwTotalQuestions: 1041,
          bTotalQuestions: 374,
          reviewedCount: 4,
          totalTopicsCount: 5,
          completedTopicsCount: 0,
          topicBreakdowns: const [
            TopicProgressSummary(
              topicName: 'Beförderung & Ladung',
              moduleCode: 'B',
              totalQuestions: 90,
            ),
            TopicProgressSummary(
              topicName: 'Eisenbahnkreuzungen',
              moduleCode: 'GW',
              totalQuestions: 44,
            ),
            TopicProgressSummary(
              topicName: 'Geschwindigkeit',
              moduleCode: 'GW',
              totalQuestions: 44,
              studiedQuestions: 2,
              reviewedQuestions: 2,
            ),
            TopicProgressSummary(
              topicName: 'Verkehrszeichen',
              moduleCode: 'GW',
              totalQuestions: 342,
              studiedQuestions: 1,
              reviewedQuestions: 1,
            ),
            TopicProgressSummary(
              topicName: 'Vorrang',
              moduleCode: 'GW',
              totalQuestions: 66,
            ),
          ],
          recentlyViewedQuestions: [
            StudentQuestionProgress(
              questionId: 'AT_GW_018',
              moduleCode: 'GW',
              languageCode: 'en',
              topic: 'Überholen',
              studyStatus: StudyStatus.reviewed,
              questionNumber: 18,
              updatedAt: DateTime(2026, 12, 4, 10, 0),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              languagePreferenceProvider.overrideWith(
                () => _FixedLanguageNotifier(AppLanguage.english),
              ),
              studentLearningSummaryProvider.overrideWith(
                (ref) => Stream.value(liveSummary),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: ProgressScreen(forceLiveView: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Transport & Cargo'), findsOneWidget);
        expect(find.text('Level Crossings'), findsOneWidget);
        expect(find.text('Driving Speed'), findsOneWidget);
        expect(find.text('Traffic Signs'), findsOneWidget);
        expect(find.text('Right of Way'), findsOneWidget);
        expect(find.text('Overtaking'), findsOneWidget);

        // No untranslated German topic labels shown in English mode
        expect(find.text('Beförderung & Ladung'), findsNothing);
        expect(find.text('Eisenbahnkreuzungen'), findsNothing);
        expect(find.text('Verkehrszeichen'), findsNothing);
        expect(find.text('Überholen'), findsNothing);
      },
    );
  });
}
