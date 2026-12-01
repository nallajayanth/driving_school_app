/// Per-question grading result returned by the backend exam evaluation API.
class ExamQuestionOutcome {
  const ExamQuestionOutcome({
    required this.questionId,
    this.selectedOptionIds = const [],
    required this.isCorrect,
    this.awardedPoints = 0,
    this.maxPoints = 0,
    this.isUnresolved = false,
  });

  final String questionId;
  final List<String> selectedOptionIds;
  final bool isCorrect;
  final int awardedPoints;
  final int maxPoints;
  final bool isUnresolved;

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      if (selectedOptionIds.isNotEmpty) 'selectedOptionIds': selectedOptionIds,
      'isCorrect': isCorrect,
      'awardedPoints': awardedPoints,
      'maxPoints': maxPoints,
      'isUnresolved': isUnresolved,
    };
  }

  factory ExamQuestionOutcome.fromJson(Map<String, dynamic> json) {
    return ExamQuestionOutcome(
      questionId: (json['questionId'] as String?) ?? '',
      selectedOptionIds: (json['selectedOptionIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isCorrect: (json['isCorrect'] as bool?) ?? false,
      awardedPoints: (json['awardedPoints'] as num?)?.toInt() ?? 0,
      maxPoints: (json['maxPoints'] as num?)?.toInt() ?? 0,
      isUnresolved: (json['isUnresolved'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamQuestionOutcome &&
          runtimeType == other.runtimeType &&
          questionId == other.questionId &&
          isCorrect == other.isCorrect &&
          awardedPoints == other.awardedPoints &&
          maxPoints == other.maxPoints &&
          isUnresolved == other.isUnresolved;

  @override
  int get hashCode =>
      Object.hash(questionId, isCorrect, awardedPoints, maxPoints, isUnresolved);
}

/// Domain model representing a completed or historical preliminary examination attempt.
class ExamAttempt {
  const ExamAttempt({
    required this.id,
    required this.dateTime,
    required this.selectedClasses,
    required this.totalQuestions,
    required this.pointsScored,
    required this.scorePercentage,
    required this.isPassed,
    this.statusLabel,
    this.requiresReview = false,
    this.unresolvedQuestions = 0,
    this.status,
    this.correctQuestions,
    this.maxPoints,
    this.questionResponses = const [],
    this.autoSubmitted = false,
  });

  final String id;
  final DateTime dateTime;
  final List<String> selectedClasses; // e.g. ["GW"], ["B"], or ["GW", "B"]
  final int totalQuestions; // e.g. 40
  final int pointsScored; // e.g. 0
  final double scorePercentage; // e.g. 0.0 (%)
  final bool isPassed;
  final String? statusLabel; // e.g. "Bestanden" / "Nicht bestanden"
  final bool requiresReview;
  final int unresolvedQuestions;
  final String? status; // 'completed' | 'requires_review' | 'ungradable'
  final int? correctQuestions;
  final int? maxPoints;
  final List<ExamQuestionOutcome> questionResponses;
  final bool autoSubmitted;

  ExamAttempt copyWith({bool? autoSubmitted}) {
    return ExamAttempt(
      id: id,
      dateTime: dateTime,
      selectedClasses: selectedClasses,
      totalQuestions: totalQuestions,
      pointsScored: pointsScored,
      scorePercentage: scorePercentage,
      isPassed: isPassed,
      statusLabel: statusLabel,
      requiresReview: requiresReview,
      unresolvedQuestions: unresolvedQuestions,
      status: status,
      correctQuestions: correctQuestions,
      maxPoints: maxPoints,
      questionResponses: questionResponses,
      autoSubmitted: autoSubmitted ?? this.autoSubmitted,
    );
  }

  String get formattedScore {
    if (requiresReview) {
      return 'Pending Review ($unresolvedQuestions unresolved)';
    }
    return '${scorePercentage.toStringAsFixed(0)}% ($pointsScored/$totalQuestions)';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateTime': dateTime.toIso8601String(),
      'selectedClasses': selectedClasses,
      'totalQuestions': totalQuestions,
      'pointsScored': pointsScored,
      'scorePercentage': scorePercentage,
      'isPassed': isPassed,
      if (statusLabel != null) 'statusLabel': statusLabel,
      'requiresReview': requiresReview,
      'unresolvedQuestions': unresolvedQuestions,
      if (status != null) 'status': status,
      if (correctQuestions != null) 'correctQuestions': correctQuestions,
      if (maxPoints != null) 'maxPoints': maxPoints,
      if (questionResponses.isNotEmpty)
        'questionResponses': questionResponses.map((e) => e.toJson()).toList(),
      if (autoSubmitted) 'autoSubmitted': autoSubmitted,
    };
  }

  factory ExamAttempt.fromJson(Map<String, dynamic> json) {
    return ExamAttempt(
      id: json['id'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      selectedClasses: (json['selectedClasses'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      totalQuestions: json['totalQuestions'] as int,
      pointsScored: json['pointsScored'] as int,
      scorePercentage: (json['scorePercentage'] as num).toDouble(),
      isPassed: json['isPassed'] as bool,
      statusLabel: json['statusLabel'] as String?,
      requiresReview: (json['requiresReview'] as bool?) ?? false,
      unresolvedQuestions: (json['unresolvedQuestions'] as num?)?.toInt() ?? 0,
      status: json['status'] as String?,
      correctQuestions: (json['correctQuestions'] as num?)?.toInt(),
      maxPoints: (json['maxPoints'] as num?)?.toInt(),
      questionResponses: (json['questionResponses'] as List<dynamic>?)
              ?.map(
                (e) =>
                    ExamQuestionOutcome.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      autoSubmitted: (json['autoSubmitted'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamAttempt &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          dateTime == other.dateTime &&
          totalQuestions == other.totalQuestions &&
          pointsScored == other.pointsScored &&
          scorePercentage == other.scorePercentage &&
          isPassed == other.isPassed &&
          requiresReview == other.requiresReview &&
          unresolvedQuestions == other.unresolvedQuestions;

  @override
  int get hashCode => Object.hash(
    id,
    dateTime,
    totalQuestions,
    pointsScored,
    scorePercentage,
    isPassed,
    requiresReview,
    unresolvedQuestions,
  );
}
