import '../../exam_history/domain/exam_attempt.dart';
import 'student_question_progress.dart';

/// Aggregated topic-level progress calculated from catalog questions,
/// Firestore study progress, and verified practice outcomes.
class TopicProgressSummary {
  const TopicProgressSummary({
    required this.topicName,
    required this.moduleCode,
    required this.totalQuestions,
    this.studiedQuestions = 0,
    this.reviewedQuestions = 0,
    this.correctQuestions = 0,
    this.incorrectQuestions = 0,
  });

  final String topicName;
  final String moduleCode;
  final int totalQuestions;
  final int studiedQuestions;
  final int reviewedQuestions;
  final int correctQuestions;
  final int incorrectQuestions;

  bool get isCompleted =>
      totalQuestions > 0 && reviewedQuestions >= totalQuestions;

  double get completionRatio => totalQuestions > 0
      ? (reviewedQuestions / totalQuestions).clamp(0.0, 1.0)
      : 0.0;

  double get studiedRatio => totalQuestions > 0
      ? (studiedQuestions / totalQuestions).clamp(0.0, 1.0)
      : 0.0;

  Map<String, dynamic> toJson() {
    return {
      'topicName': topicName,
      'moduleCode': moduleCode,
      'totalQuestions': totalQuestions,
      'studiedQuestions': studiedQuestions,
      'reviewedQuestions': reviewedQuestions,
      'correctQuestions': correctQuestions,
      'incorrectQuestions': incorrectQuestions,
    };
  }

  factory TopicProgressSummary.fromJson(Map<String, dynamic> json) {
    return TopicProgressSummary(
      topicName: (json['topicName'] as String?) ?? '',
      moduleCode: (json['moduleCode'] as String?) ?? 'GW',
      totalQuestions: (json['totalQuestions'] as int?) ?? 0,
      studiedQuestions: (json['studiedQuestions'] as int?) ?? 0,
      reviewedQuestions: (json['reviewedQuestions'] as int?) ?? 0,
      correctQuestions: (json['correctQuestions'] as int?) ?? 0,
      incorrectQuestions: (json['incorrectQuestions'] as int?) ?? 0,
    );
  }
}

/// Aggregated, verified learning metrics for an authenticated Firebase student.
///
/// Computed strictly from real stored user data:
/// - Firestore question progress (`users/{uid}/question_progress`)
/// - Firestore bookmarks (`users/{uid}/bookmarks`)
/// - Full Austrian catalog totals (classes GW & B)
/// - Verified practice answer checks & backend exam evaluation results
class StudentLearningSummary {
  const StudentLearningSummary({
    this.totalAvailableQuestions = 74,
    this.viewedCount = 0,
    this.inProgressCount = 0,
    this.reviewedCount = 0,
    this.gwReviewedCount = 0,
    this.bReviewedCount = 0,
    this.totalBookmarks = 0,
    this.recentlyViewedQuestions = const [],
    this.gwTotalQuestions = 0,
    this.bTotalQuestions = 0,
    this.gwStudiedCount = 0,
    this.bStudiedCount = 0,
    this.attemptedCount = 0,
    this.correctAnswersCount = 0,
    this.incorrectAnswersCount = 0,
    this.completedTopicsCount = 0,
    this.totalTopicsCount = 0,
    this.topicBreakdowns = const [],
    this.latestExamAttempt,
    this.totalExamsCount = 0,
    this.passedExamsCount = 0,
    this.learningStreakDays = 0,
    this.isOfflineOrCached = false,
    this.lastUpdatedAt,
  });

  final int totalAvailableQuestions;
  final int viewedCount;
  final int inProgressCount;
  final int reviewedCount;
  final int gwReviewedCount;
  final int bReviewedCount;
  final int totalBookmarks;
  final List<StudentQuestionProgress> recentlyViewedQuestions;

  final int gwTotalQuestions;
  final int bTotalQuestions;
  final int gwStudiedCount;
  final int bStudiedCount;
  final int attemptedCount;
  final int correctAnswersCount;
  final int incorrectAnswersCount;
  final int completedTopicsCount;
  final int totalTopicsCount;
  final List<TopicProgressSummary> topicBreakdowns;
  final ExamAttempt? latestExamAttempt;
  final int totalExamsCount;
  final int passedExamsCount;
  final int learningStreakDays;
  final bool isOfflineOrCached;
  final DateTime? lastUpdatedAt;

  /// Total unique questions interacted with (viewed, in progress, or reviewed).
  int get totalStudiedCount => viewedCount + inProgressCount + reviewedCount;

  /// Total verified graded answers across practice checks and exams.
  int get totalGradedAnswers => correctAnswersCount + incorrectAnswersCount;

  /// Accuracy percentage (`0..100`) when graded answers exist; `null` otherwise.
  double? get accuracyPercentage => totalGradedAnswers > 0
      ? (correctAnswersCount / totalGradedAnswers) * 100.0
      : null;

  double get overallCompletionPercentage => totalAvailableQuestions > 0
      ? (reviewedCount / totalAvailableQuestions).clamp(0.0, 1.0)
      : 0.0;

  double get gwCompletionPercentage => gwTotalQuestions > 0
      ? (gwReviewedCount / gwTotalQuestions).clamp(0.0, 1.0)
      : 0.0;

  double get bCompletionPercentage => bTotalQuestions > 0
      ? (bReviewedCount / bTotalQuestions).clamp(0.0, 1.0)
      : 0.0;

  Map<String, dynamic> toJson() {
    return {
      'totalAvailableQuestions': totalAvailableQuestions,
      'viewedCount': viewedCount,
      'inProgressCount': inProgressCount,
      'reviewedCount': reviewedCount,
      'gwReviewedCount': gwReviewedCount,
      'bReviewedCount': bReviewedCount,
      'totalBookmarks': totalBookmarks,
      'recentlyViewedQuestions': recentlyViewedQuestions
          .map((q) => q.toJson())
          .toList(),
      'gwTotalQuestions': gwTotalQuestions,
      'bTotalQuestions': bTotalQuestions,
      'gwStudiedCount': gwStudiedCount,
      'bStudiedCount': bStudiedCount,
      'attemptedCount': attemptedCount,
      'correctAnswersCount': correctAnswersCount,
      'incorrectAnswersCount': incorrectAnswersCount,
      'completedTopicsCount': completedTopicsCount,
      'totalTopicsCount': totalTopicsCount,
      'topicBreakdowns': topicBreakdowns.map((t) => t.toJson()).toList(),
      if (latestExamAttempt != null)
        'latestExamAttempt': latestExamAttempt!.toJson(),
      'totalExamsCount': totalExamsCount,
      'passedExamsCount': passedExamsCount,
      'learningStreakDays': learningStreakDays,
      'isOfflineOrCached': isOfflineOrCached,
      if (lastUpdatedAt != null)
        'lastUpdatedAt': lastUpdatedAt!.toIso8601String(),
    };
  }

  factory StudentLearningSummary.fromJson(Map<String, dynamic> json) {
    return StudentLearningSummary(
      totalAvailableQuestions: (json['totalAvailableQuestions'] as int?) ?? 74,
      viewedCount: (json['viewedCount'] as int?) ?? 0,
      inProgressCount: (json['inProgressCount'] as int?) ?? 0,
      reviewedCount: (json['reviewedCount'] as int?) ?? 0,
      gwReviewedCount: (json['gwReviewedCount'] as int?) ?? 0,
      bReviewedCount: (json['bReviewedCount'] as int?) ?? 0,
      totalBookmarks: (json['totalBookmarks'] as int?) ?? 0,
      recentlyViewedQuestions:
          (json['recentlyViewedQuestions'] as List<dynamic>?)
              ?.map(
                (e) =>
                    StudentQuestionProgress.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      gwTotalQuestions: (json['gwTotalQuestions'] as int?) ?? 0,
      bTotalQuestions: (json['bTotalQuestions'] as int?) ?? 0,
      gwStudiedCount: (json['gwStudiedCount'] as int?) ?? 0,
      bStudiedCount: (json['bStudiedCount'] as int?) ?? 0,
      attemptedCount: (json['attemptedCount'] as int?) ?? 0,
      correctAnswersCount: (json['correctAnswersCount'] as int?) ?? 0,
      incorrectAnswersCount: (json['incorrectAnswersCount'] as int?) ?? 0,
      completedTopicsCount: (json['completedTopicsCount'] as int?) ?? 0,
      totalTopicsCount: (json['totalTopicsCount'] as int?) ?? 0,
      topicBreakdowns:
          (json['topicBreakdowns'] as List<dynamic>?)
              ?.map(
                (e) =>
                    TopicProgressSummary.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      latestExamAttempt: json['latestExamAttempt'] != null
          ? ExamAttempt.fromJson(
              json['latestExamAttempt'] as Map<String, dynamic>,
            )
          : null,
      totalExamsCount: (json['totalExamsCount'] as int?) ?? 0,
      passedExamsCount: (json['passedExamsCount'] as int?) ?? 0,
      learningStreakDays: (json['learningStreakDays'] as int?) ?? 0,
      isOfflineOrCached: (json['isOfflineOrCached'] as bool?) ?? false,
      lastUpdatedAt: json['lastUpdatedAt'] != null
          ? DateTime.tryParse(json['lastUpdatedAt'] as String)
          : null,
    );
  }
}
