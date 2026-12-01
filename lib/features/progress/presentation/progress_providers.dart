import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/presentation/auth_providers.dart';
import '../../exam_history/domain/exam_attempt.dart';
import '../../exam_history/presentation/exam_providers.dart';
import '../../learning/domain/question.dart';
import '../../learning/presentation/learning_providers.dart';
import '../data/firestore_learning_progress_repository.dart';
import '../data/learning_progress_repository.dart';
import '../data/mock_learning_progress_repository.dart';
import '../data/mock_progress_repository.dart';
import '../data/practice_activity_repository.dart';
import '../data/progress_repository.dart';
import '../domain/learning_progress.dart';
import '../domain/question_bookmark.dart';
import '../domain/resume_learning_state.dart';
import '../domain/student_learning_summary.dart';
import '../domain/student_question_progress.dart';

// =============================================================================
// LEARNING PROGRESS & VERIFIED TELEMETRY REPOSITORY PROVIDERS
// =============================================================================

/// Provider exposing the mock in-memory progress repository.
final mockLearningProgressRepositoryProvider =
    Provider<MockLearningProgressRepository>((ref) {
      return MockLearningProgressRepository();
    });

/// Provider exposing the Cloud Firestore progress repository.
final firestoreLearningProgressRepositoryProvider =
    Provider<FirestoreLearningProgressRepository>((ref) {
      return FirestoreLearningProgressRepository();
    });

/// Provider exposing local user-scoped verified practice & offline exam cache.
final practiceActivityRepositoryProvider = Provider<PracticeActivityRepository>(
  (ref) => PracticeActivityRepository(),
);

/// Provider exposing the active [LearningProgressRepository] implementation.
final learningProgressRepositoryProvider = Provider<LearningProgressRepository>(
  (ref) {
    final isDemoMode = ref.watch(isDemoModeProvider);
    if (isDemoMode) {
      return ref.watch(mockLearningProgressRepositoryProvider);
    }

    try {
      if (Firebase.apps.isNotEmpty) {
        return ref.watch(firestoreLearningProgressRepositoryProvider);
      }
    } catch (_) {
      // Firebase uninitialized in unit test environment
    }

    return ref.watch(mockLearningProgressRepositoryProvider);
  },
);

/// Tracks whether the latest exam history fetch fell back to cached data
/// because the network/backend was unreachable.
class IsExamHistoryOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOffline(bool offline) {
    if (state != offline) {
      state = offline;
    }
  }
}

final isExamHistoryOfflineProvider =
    NotifierProvider<IsExamHistoryOfflineNotifier, bool>(
      () => IsExamHistoryOfflineNotifier(),
    );

/// Reactive user-scoped map of verified practice check outcomes (`questionId` -> outcome).
class PracticeActivityNotifier
    extends AsyncNotifier<Map<String, PracticeQuestionOutcome>> {
  @override
  Future<Map<String, PracticeQuestionOutcome>> build() async {
    final isDemo = ref.watch(isDemoModeProvider);
    final uid = ref.watch(currentUserProvider.select((u) => u.asData?.value?.id));
    final effectiveUid = isDemo ? 'demo_user' : uid;
    if (effectiveUid == null || effectiveUid.isEmpty) {
      return const {};
    }
    final repo = ref.watch(practiceActivityRepositoryProvider);
    return repo.getPracticeOutcomes(effectiveUid);
  }

  Future<void> recordCheck({
    required String questionId,
    required String moduleCode,
    required bool isCorrect,
    String? topic,
    int? questionNumber,
    DateTime? checkedAt,
  }) async {
    final isDemo = ref.read(isDemoModeProvider);
    final uid = ref.read(currentUserProvider).asData?.value?.id;
    final effectiveUid = isDemo ? 'demo_user' : uid;
    if (effectiveUid == null || effectiveUid.isEmpty) return;

    final repo = ref.read(practiceActivityRepositoryProvider);
    final updated = await repo.recordPracticeCheck(
      uid: effectiveUid,
      questionId: questionId,
      moduleCode: moduleCode,
      isCorrect: isCorrect,
      topic: topic,
      questionNumber: questionNumber,
      checkedAt: checkedAt,
    );
    state = AsyncValue.data(Map.unmodifiable(updated));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final practiceActivityMapProvider = AsyncNotifierProvider<
  PracticeActivityNotifier,
  Map<String, PracticeQuestionOutcome>
>(() => PracticeActivityNotifier());

/// StreamProvider exposing the current student's map of question progress (questionId -> progress).
/// Scoped strictly to [currentUserProvider] + [isDemoModeProvider] so user switches reset cleanly.
final studentProgressMapProvider =
    StreamProvider<Map<String, StudentQuestionProgress>>((ref) {
      final isDemo = ref.watch(isDemoModeProvider);
      final uid = ref.watch(currentUserProvider.select((u) => u.asData?.value?.id));
      final repo = ref.watch(learningProgressRepositoryProvider);

      if (!isDemo && repo is FirestoreLearningProgressRepository) {
        if (uid == null || uid.isEmpty) {
          repo.clearCache();
          return Stream.value(const <String, StudentQuestionProgress>{});
        }
      }
      return repo.watchQuestionProgressMap();
    });

/// Family provider returning progress for a specific question ID.
final singleQuestionProgressProvider =
    Provider.family<StudentQuestionProgress?, String>((ref, questionId) {
      final progressMap =
          ref.watch(studentProgressMapProvider).value ?? const {};
      return progressMap[questionId];
    });

/// StreamProvider exposing all bookmarked questions for the current student.
final bookmarksListProvider = StreamProvider<List<QuestionBookmark>>((ref) {
  final isDemo = ref.watch(isDemoModeProvider);
  final uid = ref.watch(currentUserProvider.select((u) => u.asData?.value?.id));
  final repo = ref.watch(learningProgressRepositoryProvider);

  if (!isDemo && repo is FirestoreLearningProgressRepository) {
    if (uid == null || uid.isEmpty) {
      return Stream.value(const <QuestionBookmark>[]);
    }
  }
  return repo.watchBookmarks();
});

/// Family provider returning whether a specific question is currently bookmarked.
final isQuestionBookmarkedProvider = Provider.family<bool, String>((
  ref,
  questionId,
) {
  final bookmarks = ref.watch(bookmarksListProvider).value ?? const [];
  return bookmarks.any((b) => b.questionId == questionId);
});

/// StreamProvider exposing the active resume learning checkpoint.
final resumeLearningStateProvider = StreamProvider<ResumeLearningState?>((ref) {
  final isDemo = ref.watch(isDemoModeProvider);
  final uid = ref.watch(currentUserProvider.select((u) => u.asData?.value?.id));
  final repo = ref.watch(learningProgressRepositoryProvider);

  if (!isDemo && repo is FirestoreLearningProgressRepository) {
    if (uid == null || uid.isEmpty) {
      return Stream.value(null);
    }
  }
  return repo.watchResumeLearningState();
});

/// Pure aggregation function computing [StudentLearningSummary] strictly from
/// real stored user records and catalog questions without fabricated defaults.
StudentLearningSummary computeVerifiedLearningSummary({
  required Map<String, StudentQuestionProgress> progressMap,
  required List<QuestionBookmark> bookmarks,
  required Map<String, PracticeQuestionOutcome> practiceOutcomes,
  required List<ExamAttempt> examHistory,
  required List<Question> gwQuestions,
  required List<Question> bQuestions,
  bool isOfflineOrCached = false,
  DateTime? referenceNow,
}) {
  final gwTotal = gwQuestions.length;
  final bTotal = bQuestions.length;
  final catalogTotal = gwTotal + bTotal;

  int viewed = 0;
  int inProgress = 0;
  int reviewed = 0;
  int gwReviewed = 0;
  int bReviewed = 0;

  final gwStudiedIds = <String>{};
  final bStudiedIds = <String>{};
  final attemptedIds = <String>{};

  for (final entry in progressMap.entries) {
    final p = entry.value;
    final module = p.moduleCode.toUpperCase();
    if (module == 'GW') {
      gwStudiedIds.add(p.questionId);
    } else if (module == 'B') {
      bStudiedIds.add(p.questionId);
    }

    switch (p.studyStatus) {
      case StudyStatus.viewed:
        viewed++;
        break;
      case StudyStatus.inProgress:
        inProgress++;
        attemptedIds.add(p.questionId);
        break;
      case StudyStatus.reviewed:
        reviewed++;
        attemptedIds.add(p.questionId);
        if (module == 'GW') {
          gwReviewed++;
        } else if (module == 'B') {
          bReviewed++;
        }
        break;
    }
  }

  for (final outcome in practiceOutcomes.values) {
    attemptedIds.add(outcome.questionId);
    final module = outcome.moduleCode.toUpperCase();
    if (module == 'GW') {
      gwStudiedIds.add(outcome.questionId);
    } else if (module == 'B') {
      bStudiedIds.add(outcome.questionId);
    }
  }

  // Merge latest verified per-question grading from both exams and practice checks.
  final verifiedByQuestion = <String, ({bool isCorrect, DateTime at})>{};
  final sortedExamsAsc = List<ExamAttempt>.from(examHistory)
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  for (final attempt in sortedExamsAsc) {
    for (final resp in attempt.questionResponses) {
      if (resp.isUnresolved || resp.questionId.isEmpty) continue;
      attemptedIds.add(resp.questionId);
      final prev = verifiedByQuestion[resp.questionId];
      if (prev == null || !attempt.dateTime.isBefore(prev.at)) {
        verifiedByQuestion[resp.questionId] = (
          isCorrect: resp.isCorrect,
          at: attempt.dateTime,
        );
      }
    }
  }

  for (final outcome in practiceOutcomes.values) {
    final prev = verifiedByQuestion[outcome.questionId];
    if (prev == null || !outcome.checkedAt.isBefore(prev.at)) {
      verifiedByQuestion[outcome.questionId] = (
        isCorrect: outcome.isCorrect,
        at: outcome.checkedAt,
      );
    }
  }

  int correctCount = 0;
  int incorrectCount = 0;
  if (verifiedByQuestion.isNotEmpty) {
    for (final v in verifiedByQuestion.values) {
      if (v.isCorrect) {
        correctCount++;
      } else {
        incorrectCount++;
      }
    }
  } else if (examHistory.isNotEmpty) {
    // Summary-only exam fallback when backend attempt omits questionResponses
    for (final attempt in examHistory) {
      if (attempt.requiresReview || attempt.correctQuestions == null) continue;
      final c = attempt.correctQuestions!.clamp(0, attempt.totalQuestions);
      final inc = (attempt.totalQuestions - c).clamp(0, attempt.totalQuestions);
      correctCount += c;
      incorrectCount += inc;
    }
  }

  // Topic-wise breakdowns using real loaded catalog questions
  final topicMap = <String, _TopicAccumulator>{};
  for (final q in [...gwQuestions, ...bQuestions]) {
    final module = q.drivingClassId.toUpperCase();
    final rawTopic = q.topic?.trim() ?? '';
    final topicName = rawTopic.isNotEmpty ? rawTopic : 'General';
    final key = '$module::$topicName';
    final acc = topicMap.putIfAbsent(
      key,
      () => _TopicAccumulator(topicName: topicName, moduleCode: module),
    );
    acc.totalQuestions++;

    final prog = progressMap[q.id];
    final outcome = practiceOutcomes[q.id];
    if (prog != null || outcome != null) {
      acc.studiedQuestions++;
    }
    if (prog?.studyStatus == StudyStatus.reviewed) {
      acc.reviewedQuestions++;
    }
    final verified = verifiedByQuestion[q.id];
    if (verified != null) {
      if (verified.isCorrect) {
        acc.correctQuestions++;
      } else {
        acc.incorrectQuestions++;
      }
    }
  }

  final topicBreakdowns =
      topicMap.values.map((a) => a.build()).toList()
        ..sort((a, b) {
          final aActive = a.studiedQuestions > 0 ? 0 : 1;
          final bActive = b.studiedQuestions > 0 ? 0 : 1;
          if (aActive != bActive) return aActive.compareTo(bActive);
          final modCmp = a.moduleCode.compareTo(b.moduleCode);
          if (modCmp != 0) return modCmp;
          return a.topicName.compareTo(b.topicName);
        });

  final completedTopicsCount =
      topicBreakdowns.where((t) => t.isCompleted).length;

  // Exam summary metrics
  final sortedExamsDesc = List<ExamAttempt>.from(examHistory)
    ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  final latestExamAttempt =
      sortedExamsDesc.isNotEmpty ? sortedExamsDesc.first : null;
  final passedExamsCount =
      sortedExamsDesc.where((e) => e.isPassed && !e.requiresReview).length;

  // Honest study streak computed strictly from stored activity timestamps
  final activeDays = <DateTime>{};
  DateTime? latestTimestamp;

  void recordDate(DateTime? dt) {
    if (dt == null) return;
    final local = dt.toLocal();
    activeDays.add(DateTime(local.year, local.month, local.day));
    if (latestTimestamp == null || dt.isAfter(latestTimestamp!)) {
      latestTimestamp = dt;
    }
  }

  for (final p in progressMap.values) {
    recordDate(p.firstViewedAt);
    recordDate(p.lastViewedAt);
    recordDate(p.updatedAt);
  }
  for (final o in practiceOutcomes.values) {
    recordDate(o.checkedAt);
  }
  for (final e in examHistory) {
    recordDate(e.dateTime);
  }

  final nowLocal = (referenceNow ?? DateTime.now()).toLocal();
  final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
  final yesterday = today.subtract(const Duration(days: 1));
  int streak = 0;
  DateTime? cursor;
  if (activeDays.contains(today)) {
    cursor = today;
  } else if (activeDays.contains(yesterday)) {
    cursor = yesterday;
  }
  while (cursor != null && activeDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  // Merge progress records with any practice check outcomes for recent list
  final activityByQuestion = Map<String, StudentQuestionProgress>.from(progressMap);
  for (final outcome in practiceOutcomes.values) {
    final existing = activityByQuestion[outcome.questionId];
    if (existing == null) {
      activityByQuestion[outcome.questionId] = StudentQuestionProgress(
        questionId: outcome.questionId,
        moduleCode: outcome.moduleCode,
        languageCode: 'en',
        topic: outcome.topic,
        studyStatus:
            outcome.isCorrect ? StudyStatus.reviewed : StudyStatus.inProgress,
        firstViewedAt: outcome.checkedAt,
        lastViewedAt: outcome.checkedAt,
        updatedAt: outcome.checkedAt,
        questionNumber: outcome.questionNumber,
      );
    } else {
      final existingAt = existing.updatedAt ??
          existing.lastViewedAt ??
          existing.firstViewedAt;
      if (existingAt == null || outcome.checkedAt.isAfter(existingAt)) {
        activityByQuestion[outcome.questionId] = existing.copyWith(
          updatedAt: outcome.checkedAt,
          lastViewedAt: outcome.checkedAt,
        );
      }
    }
  }

  final recentSorted = activityByQuestion.values.toList()
    ..sort((a, b) {
      final aTime = a.updatedAt ??
          a.lastViewedAt ??
          a.firstViewedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.updatedAt ??
          b.lastViewedAt ??
          b.firstViewedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

  return StudentLearningSummary(
    totalAvailableQuestions: catalogTotal,
    viewedCount: viewed,
    inProgressCount: inProgress,
    reviewedCount: reviewed,
    gwReviewedCount: gwReviewed,
    bReviewedCount: bReviewed,
    totalBookmarks: bookmarks.length,
    recentlyViewedQuestions: recentSorted.take(10).toList(),
    gwTotalQuestions: gwTotal,
    bTotalQuestions: bTotal,
    gwStudiedCount: gwStudiedIds.length,
    bStudiedCount: bStudiedIds.length,
    attemptedCount: attemptedIds.length,
    correctAnswersCount: correctCount,
    incorrectAnswersCount: incorrectCount,
    completedTopicsCount: completedTopicsCount,
    totalTopicsCount: topicBreakdowns.length,
    topicBreakdowns: topicBreakdowns,
    latestExamAttempt: latestExamAttempt,
    totalExamsCount: sortedExamsDesc.length,
    passedExamsCount: passedExamsCount,
    learningStreakDays: streak,
    isOfflineOrCached: isOfflineOrCached,
    lastUpdatedAt: latestTimestamp,
  );
}

class _TopicAccumulator {
  _TopicAccumulator({required this.topicName, required this.moduleCode});

  final String topicName;
  final String moduleCode;
  int totalQuestions = 0;
  int studiedQuestions = 0;
  int reviewedQuestions = 0;
  int correctQuestions = 0;
  int incorrectQuestions = 0;

  TopicProgressSummary build() {
    return TopicProgressSummary(
      topicName: topicName,
      moduleCode: moduleCode,
      totalQuestions: totalQuestions,
      studiedQuestions: studiedQuestions,
      reviewedQuestions: reviewedQuestions,
      correctQuestions: correctQuestions,
      incorrectQuestions: incorrectQuestions,
    );
  }
}

/// StreamProvider exposing the aggregate learning summary for Progress, Dashboard & Profile.
///
/// - In live authenticated Firebase mode, aggregates real Firestore study progress,
///   bookmarks, full catalog counts, verified practice checks, and backend exam results.
/// - In Demo Mode or mock unit tests, delegates cleanly to [LearningProgressRepository.watchLearningSummary].
final studentLearningSummaryProvider = StreamProvider<StudentLearningSummary>((
  ref,
) {
  final isDemo = ref.watch(isDemoModeProvider);
  final uid = ref.watch(currentUserProvider.select((u) => u.asData?.value?.id));
  final repo = ref.watch(learningProgressRepositoryProvider);

  if (repo is! FirestoreLearningProgressRepository) {
    return repo.watchLearningSummary();
  }

  if (!isDemo && (uid == null || uid.isEmpty)) {
    return Stream.value(const StudentLearningSummary(totalAvailableQuestions: 0));
  }

  final progressAsync = ref.watch(studentProgressMapProvider);
  if (progressAsync.hasError && !progressAsync.hasValue) {
    return Stream.error(
      progressAsync.error!,
      progressAsync.stackTrace ?? StackTrace.current,
    );
  }
  if (progressAsync.isLoading && !progressAsync.hasValue) {
    return const Stream.empty();
  }

  final progressMap = progressAsync.value ?? const <String, StudentQuestionProgress>{};
  final bookmarks =
      ref.watch(bookmarksListProvider).value ?? const <QuestionBookmark>[];
  final practiceOutcomes =
      ref.watch(practiceActivityMapProvider).value ??
      const <String, PracticeQuestionOutcome>{};
  final examHistory =
      ref.watch(examHistoryProvider).value ?? const <ExamAttempt>[];
  final isOfflineExam = ref.watch(isExamHistoryOfflineProvider);
  final gwQuestions =
      ref.watch(classQuestionsProvider('GW')).value ?? const <Question>[];
  final bQuestions =
      ref.watch(classQuestionsProvider('B')).value ?? const <Question>[];

  final isOfflineOrCached = repo.lastSnapshotFromCache || isOfflineExam;

  return Stream.value(
    computeVerifiedLearningSummary(
      progressMap: progressMap,
      bookmarks: bookmarks,
      practiceOutcomes: practiceOutcomes,
      examHistory: examHistory,
      gwQuestions: gwQuestions,
      bQuestions: bQuestions,
      isOfflineOrCached: isOfflineOrCached,
    ),
  );
});

// =============================================================================
// BACKWARD COMPATIBILITY: LEITNER / MOCK REPOSITORY PROVIDERS (DEMO MODE ONLY)
// =============================================================================

/// Legacy Provider exposing [ProgressRepository] for mock Leitner box visualization.
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return MockProgressRepository();
});

/// Legacy AsyncNotifier managing mock Leitner progress state.
class ProgressNotifier extends AsyncNotifier<LearningProgress> {
  @override
  Future<LearningProgress> build() async {
    final repo = ref.watch(progressRepositoryProvider);
    return repo.getLearningProgress();
  }

  Future<void> refresh() async {
    final repo = ref.read(progressRepositoryProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return repo.refreshProgress();
    });
  }
}

/// Legacy Provider exposing reactive mock Leitner progress.
final learningProgressProvider =
    AsyncNotifierProvider<ProgressNotifier, LearningProgress>(() {
      return ProgressNotifier();
    });
