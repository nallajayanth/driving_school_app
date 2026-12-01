import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:driving_school_mobile_app/features/exam_history/domain/exam_attempt.dart';
import 'package:driving_school_mobile_app/features/learning/domain/question.dart';
import 'package:driving_school_mobile_app/features/progress/data/practice_activity_repository.dart';
import 'package:driving_school_mobile_app/features/progress/domain/question_bookmark.dart';
import 'package:driving_school_mobile_app/features/progress/domain/student_question_progress.dart';
import 'package:driving_school_mobile_app/features/progress/presentation/progress_providers.dart';
import 'package:driving_school_mobile_app/features/progress/presentation/progress_screen.dart';
import 'package:driving_school_mobile_app/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  List<Question> buildCatalog() {
    return const [
      Question(
        id: 'Q1',
        questionNumber: 1,
        drivingClassId: 'GW',
        topic: 'Right of Way',
        text: 'Q1 text',
      ),
      Question(
        id: 'Q2',
        questionNumber: 2,
        drivingClassId: 'GW',
        topic: 'Right of Way',
        text: 'Q2 text',
      ),
      Question(
        id: 'Q3',
        questionNumber: 3,
        drivingClassId: 'GW',
        topic: 'Speed Limits',
        text: 'Q3 text',
      ),
      Question(
        id: 'Q4',
        questionNumber: 4,
        drivingClassId: 'B',
        topic: 'Vehicle Safety',
        text: 'Q4 text',
      ),
    ];
  }

  group('Learning Progress Real-Data Repair Tests', () {
    test('Returns honest zero metrics with real catalog totals when user has no activity', () {
      final catalog = buildCatalog();
      final gw = catalog.where((q) => q.drivingClassId == 'GW').toList();
      final b = catalog.where((q) => q.drivingClassId == 'B').toList();

      final summary = computeVerifiedLearningSummary(
        progressMap: const {},
        bookmarks: const [],
        practiceOutcomes: const {},
        examHistory: const [],
        gwQuestions: gw,
        bQuestions: b,
      );

      expect(summary.totalAvailableQuestions, 4); // Real catalog count, never hardcoded 74
      expect(summary.gwTotalQuestions, 3);
      expect(summary.bTotalQuestions, 1);
      expect(summary.attemptedCount, 0);
      expect(summary.viewedCount, 0);
      expect(summary.inProgressCount, 0);
      expect(summary.reviewedCount, 0);
      expect(summary.correctAnswersCount, 0);
      expect(summary.incorrectAnswersCount, 0);
      expect(summary.accuracyPercentage, isNull);
      expect(summary.completedTopicsCount, 0);
      expect(summary.totalTopicsCount, 3);
      expect(summary.learningStreakDays, 0);
      expect(summary.latestExamAttempt, isNull);
    });

    test('Updates attempted, correct/incorrect, accuracy, topic completion, exams & streak from real stored data', () {
      final now = DateTime(2026, 12, 1, 10, 0);
      final yesterday = DateTime(2026, 11, 30, 15, 0);
      final catalog = buildCatalog();
      final gw = catalog.where((q) => q.drivingClassId == 'GW').toList();
      final b = catalog.where((q) => q.drivingClassId == 'B').toList();

      final progressMap = {
        'Q1': StudentQuestionProgress(
          questionId: 'Q1',
          moduleCode: 'GW',
          topic: 'Right of Way',
          questionNumber: 1,
          studyStatus: StudyStatus.reviewed,
          firstViewedAt: yesterday,
          lastViewedAt: now,
          updatedAt: now,
        ),
        'Q2': StudentQuestionProgress(
          questionId: 'Q2',
          moduleCode: 'GW',
          topic: 'Right of Way',
          questionNumber: 2,
          studyStatus: StudyStatus.reviewed,
          firstViewedAt: yesterday,
          lastViewedAt: now,
          updatedAt: now,
        ),
        'Q3': StudentQuestionProgress(
          questionId: 'Q3',
          moduleCode: 'GW',
          topic: 'Speed Limits',
          questionNumber: 3,
          studyStatus: StudyStatus.inProgress,
          firstViewedAt: now,
          lastViewedAt: now,
          updatedAt: now,
        ),
        'Q4': StudentQuestionProgress(
          questionId: 'Q4',
          moduleCode: 'B',
          topic: 'Vehicle Safety',
          questionNumber: 4,
          studyStatus: StudyStatus.viewed,
          firstViewedAt: now,
          lastViewedAt: now,
          updatedAt: now,
        ),
      };

      final practiceOutcomes = {
        'Q1': PracticeQuestionOutcome(
          questionId: 'Q1',
          moduleCode: 'GW',
          topic: 'Right of Way',
          questionNumber: 1,
          isCorrect: true,
          checkedAt: now,
        ),
        'Q3': PracticeQuestionOutcome(
          questionId: 'Q3',
          moduleCode: 'GW',
          topic: 'Speed Limits',
          questionNumber: 3,
          isCorrect: false,
          checkedAt: now,
        ),
      };

      final examHistory = [
        ExamAttempt(
          id: 'exam_1',
          dateTime: yesterday,
          selectedClasses: const ['GW'],
          totalQuestions: 2,
          pointsScored: 5,
          maxPoints: 6,
          correctQuestions: 1,
          scorePercentage: 83.0,
          isPassed: true,
          questionResponses: const [
            ExamQuestionOutcome(questionId: 'Q2', isCorrect: true),
            ExamQuestionOutcome(questionId: 'Q1', isCorrect: false),
          ],
        ),
      ];

      final bookmarks = [
        QuestionBookmark(
          questionId: 'Q1',
          moduleCode: 'GW',
          questionNumber: 1,
          createdAt: now,
        ),
      ];

      final summary = computeVerifiedLearningSummary(
        progressMap: progressMap,
        bookmarks: bookmarks,
        practiceOutcomes: practiceOutcomes,
        examHistory: examHistory,
        gwQuestions: gw,
        bQuestions: b,
        isOfflineOrCached: false,
        referenceNow: now,
      );

      // Q1 reviewed, Q2 reviewed, Q3 inProgress -> 3 attempted; Q4 viewed -> 1 viewed
      expect(summary.viewedCount, 1);
      expect(summary.inProgressCount, 1);
      expect(summary.reviewedCount, 2);
      expect(summary.attemptedCount, 3);
      expect(summary.totalStudiedCount, 4);
      expect(summary.gwReviewedCount, 2);
      expect(summary.bReviewedCount, 0);
      expect(summary.totalBookmarks, 1);

      // Latest outcome per question:
      // Q1: practice check at `now` overrides yesterday's exam -> correct
      // Q2: yesterday's exam -> correct
      // Q3: practice check at `now` -> incorrect
      // => 2 correct, 1 incorrect => 66.67%
      expect(summary.correctAnswersCount, 2);
      expect(summary.incorrectAnswersCount, 1);
      expect(summary.accuracyPercentage, closeTo(66.666, 0.01));

      // Topic completion: "Right of Way" has 2/2 reviewed -> completed!
      expect(summary.completedTopicsCount, 1);
      expect(summary.totalTopicsCount, 3);
      final rightOfWay = summary.topicBreakdowns.firstWhere(
        (t) => t.topicName == 'Right of Way',
      );
      expect(rightOfWay.isCompleted, isTrue);

      // Exam summary & 2-day honest streak (yesterday + today)
      expect(summary.totalExamsCount, 1);
      expect(summary.passedExamsCount, 1);
      expect(summary.latestExamAttempt?.id, 'exam_1');
      expect(summary.learningStreakDays, 2);
    });

    test('Strict user isolation in PracticeActivityRepository (practice checks & cached exams)', () async {
      final repo = PracticeActivityRepository();

      await repo.recordPracticeCheck(
        uid: 'uid_alice',
        questionId: 'Q10',
        moduleCode: 'GW',
        isCorrect: true,
        questionNumber: 10,
      );
      await repo.recordPracticeCheck(
        uid: 'uid_bob',
        questionId: 'Q20',
        moduleCode: 'B',
        isCorrect: false,
        questionNumber: 20,
      );

      final aliceMap = await repo.getPracticeOutcomes('uid_alice');
      final bobMap = await repo.getPracticeOutcomes('uid_bob');
      expect(aliceMap.keys, ['Q10']);
      expect(aliceMap['Q10']?.isCorrect, isTrue);
      expect(bobMap.keys, ['Q20']);
      expect(bobMap['Q20']?.isCorrect, isFalse);

      // Cached exam isolation
      final aliceExam = ExamAttempt(
        id: 'alice_exam',
        dateTime: DateTime(2026, 12, 1),
        selectedClasses: const ['GW'],
        totalQuestions: 40,
        pointsScored: 36,
        correctQuestions: 36,
        scorePercentage: 90,
        isPassed: true,
      );
      await repo.cacheExamHistory('uid_alice', [aliceExam]);

      expect((await repo.getCachedExamHistory('uid_alice')).length, 1);
      expect(await repo.getCachedExamHistory('uid_bob'), isEmpty);

      // Clearing Alice must not touch Bob
      await repo.clearUserLocalActivity('uid_alice');
      expect(await repo.getPracticeOutcomes('uid_alice'), isEmpty);
      expect(await repo.getCachedExamHistory('uid_alice'), isEmpty);
      expect((await repo.getPracticeOutcomes('uid_bob')).keys, ['Q20']);
    });

    testWidgets('ProgressScreen renders verified live metrics, topic progress, latest exam, and offline banner cleanly', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(450, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final catalog = buildCatalog();
      final gw = catalog.where((q) => q.drivingClassId == 'GW').toList();
      final b = catalog.where((q) => q.drivingClassId == 'B').toList();
      final now = DateTime(2026, 12, 1, 10, 0);

      final liveSummary = computeVerifiedLearningSummary(
        progressMap: {
          'Q1': StudentQuestionProgress(
            questionId: 'Q1',
            moduleCode: 'GW',
            topic: 'Right of Way',
            questionNumber: 1,
            studyStatus: StudyStatus.reviewed,
            firstViewedAt: now,
            lastViewedAt: now,
            updatedAt: now,
          ),
        },
        bookmarks: const [],
        practiceOutcomes: {
          'Q1': PracticeQuestionOutcome(
            questionId: 'Q1',
            moduleCode: 'GW',
            topic: 'Right of Way',
            questionNumber: 1,
            isCorrect: true,
            checkedAt: now,
          ),
        },
        examHistory: [
          ExamAttempt(
            id: 'exam_live_1',
            dateTime: now,
            selectedClasses: const ['GW'],
            totalQuestions: 40,
            pointsScored: 35,
            maxPoints: 40,
            correctQuestions: 35,
            scorePercentage: 87.5,
            isPassed: true,
          ),
        ],
        gwQuestions: gw,
        bQuestions: b,
        isOfflineOrCached: true,
        referenceNow: now,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studentLearningSummaryProvider.overrideWith(
              (ref) => Stream.value(liveSummary),
            ),
            practiceActivityMapProvider.overrideWith(
              () => _StaticPracticeActivityNotifier({
                'Q1': PracticeQuestionOutcome(
                  questionId: 'Q1',
                  moduleCode: 'GW',
                  topic: 'Right of Way',
                  questionNumber: 1,
                  isCorrect: true,
                  checkedAt: now,
                ),
              }),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ProgressScreen(forceLiveView: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Offline cached indicator shown
      expect(
        find.text('OFFLINE MODE · SHOWING CACHED DATA (MAY BE OUTDATED)'),
        findsOneWidget,
      );
      expect(find.text('Learning progress'), findsOneWidget);
      expect(find.text('Verified Answer Accuracy'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget); // GW 1 of 3
      expect(find.text('0 / 1'), findsNWidgets(3)); // B + 2 single-question topics
      expect(find.text('Topic-wise Progress'), findsOneWidget);
      expect(find.text('Right of Way'), findsWidgets);
      expect(find.text('Latest Examination Result'), findsOneWidget);
      expect(find.text('1 examination taken'), findsOneWidget);
      expect(find.text('Passed'), findsOneWidget);
      expect(find.text('Recent Practice Activity'), findsOneWidget);
      expect(find.text('Question #1'), findsOneWidget);
    });
  });
}

class _StaticPracticeActivityNotifier extends PracticeActivityNotifier {
  _StaticPracticeActivityNotifier(this.initial);
  final Map<String, PracticeQuestionOutcome> initial;

  @override
  Future<Map<String, PracticeQuestionOutcome>> build() async => initial;
}
