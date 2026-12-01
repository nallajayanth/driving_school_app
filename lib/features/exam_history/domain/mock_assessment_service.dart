import '../../learning/domain/question.dart';
import 'exam_attempt.dart';

/// Pure domain service that calculates mock examination scores and attempts.
///
/// IMPORTANT:
/// Official passing thresholds (e.g. 80% vs 90%), question point weighting,
/// negative scoring, and bonus question rules have not yet been confirmed by
/// the Powerdrive backend API.
///
/// This service provides a deterministic, clearly documented demonstration-only
/// evaluation so the UI and results screens can be demonstrated safely.
class MockAssessmentService {
  const MockAssessmentService();

  /// Evaluates user responses against question answer options.
  /// Produces a domain [ExamAttempt] tagged with a demonstration status label.
  ///
  /// Supports both multi-selection [Map<String, Set<String>>] and single-selection [Map<String, String>].
  ExamAttempt evaluateMockExam({
    required List<Question> questions,
    required dynamic
    selectedAnswers, // Map<String, Set<String>> or Map<String, String>
    required List<String> selectedClasses,
    bool autoSubmitted = false,
  }) {
    int pointsScored = 0;
    final List<ExamQuestionOutcome> questionResponses = [];

    for (final question in questions) {
      final rawAnswer = selectedAnswers is Map
          ? selectedAnswers[question.id]
          : null;
      final Set<String> chosenIds = switch (rawAnswer) {
        Set<String> s => s,
        Iterable i => i.map((e) => e.toString()).toSet(),
        String s when s.isNotEmpty => {s},
        _ => const <String>{},
      };

      bool isQuestionCorrect = false;
      if (chosenIds.isNotEmpty) {
        final correctOptionIds = question.options
            .where((opt) => opt.isCorrect == true)
            .map((opt) => opt.id)
            .toSet();

        // For mock questions where verified answers exist:
        if (correctOptionIds.isNotEmpty) {
          if (chosenIds.length == correctOptionIds.length &&
              chosenIds.containsAll(correctOptionIds)) {
            pointsScored++;
            isQuestionCorrect = true;
          }
        }
      }

      questionResponses.add(
        ExamQuestionOutcome(
          questionId: question.id,
          selectedOptionIds: chosenIds.toList(),
          isCorrect: isQuestionCorrect,
          awardedPoints: isQuestionCorrect ? 1 : 0,
          maxPoints: 1,
        ),
      );
    }

    final totalQuestions = questions.length;
    final scorePercentage = totalQuestions > 0
        ? (pointsScored / totalQuestions) * 100.0
        : 0.0;

    // Demonstration-only threshold: 80% passing rule marked as demo
    final isPassed = scorePercentage >= 80.0;
    final statusLabel = isPassed
        ? 'Bestanden (Demo)'
        : 'Nicht bestanden (Demo)';

    return ExamAttempt(
      id: 'attempt_${DateTime.now().millisecondsSinceEpoch}',
      dateTime: DateTime.now(),
      selectedClasses: selectedClasses,
      totalQuestions: totalQuestions,
      pointsScored: pointsScored,
      scorePercentage: scorePercentage,
      isPassed: isPassed,
      statusLabel: statusLabel,
      correctQuestions: pointsScored,
      maxPoints: totalQuestions,
      questionResponses: questionResponses,
      autoSubmitted: autoSubmitted,
    );
  }
}
