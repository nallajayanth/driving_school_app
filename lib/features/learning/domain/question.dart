/// Domain model representing a single answer option for a driving theory question.
class QuestionAnswerOption {
  const QuestionAnswerOption({
    required this.id,
    required this.text,
    this.originalOptionId,
    this.textDe,
    this.textEn,
    this.isCorrect, // Nullable pending verified answer disclosure rules
  });

  final String id;
  final String text;
  final String? originalOptionId;
  final String? textDe;
  final String? textEn;
  final bool? isCorrect;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      if (originalOptionId != null) 'originalOptionId': originalOptionId,
      if (textDe != null) 'textDe': textDe,
      if (textEn != null) 'textEn': textEn,
      if (isCorrect != null) 'isCorrect': isCorrect,
    };
  }

  factory QuestionAnswerOption.fromJson(Map<String, dynamic> json) {
    return QuestionAnswerOption(
      id: json['id'] as String,
      text: json['text'] as String,
      originalOptionId: json['originalOptionId'] as String?,
      textDe: json['textDe'] as String?,
      textEn: json['textEn'] as String?,
      isCorrect: json['isCorrect'] as bool?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionAnswerOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          originalOptionId == other.originalOptionId &&
          textDe == other.textDe &&
          textEn == other.textEn &&
          isCorrect == other.isCorrect;

  @override
  int get hashCode => Object.hash(
    id,
    text,
    originalOptionId,
    textDe,
    textEn,
    isCorrect,
  );
}

/// Selection mode indicating whether one or multiple answers may be chosen.
enum QuestionSelectionMode {
  single,
  multiple,
  unknown;

  static QuestionSelectionMode fromString(String? value) {
    if (value == null) return QuestionSelectionMode.unknown;
    switch (value.trim().toLowerCase()) {
      case 'single':
      case 'single_select':
      case 'single_choice':
        return QuestionSelectionMode.single;
      case 'multiple':
      case 'multi_select':
      case 'multiple_choice':
        return QuestionSelectionMode.multiple;
      default:
        return QuestionSelectionMode.unknown;
    }
  }

  String toJson() => name;
}

/// Domain model representing a driving theory examination question.
class Question {
  const Question({
    required this.id,
    required this.questionNumber,
    required this.drivingClassId,
    this.originalQuestionId,
    this.learningUnitId,
    required this.text,
    this.textDe,
    this.textEn,
    this.mediaUrl,
    this.options = const [],
    this.selectionMode = QuestionSelectionMode.unknown,
    this.difficulty,
    this.topicId,
    this.topic,
    this.subTopic,
    this.classification,
    this.points,
    this.sourceIds = const [],
    this.requiresImage = false,
    this.countryCode,
    this.languageCode,
    this.translations,
    this.metadata,
  });

  final String id;
  final int questionNumber; // e.g. 1278 as seen in question lookup
  final String drivingClassId; // e.g. "GW", "B"
  final String? originalQuestionId;
  final String? learningUnitId;
  final String text;
  final String? textDe;
  final String? textEn;
  final String? mediaUrl;
  final List<QuestionAnswerOption> options;
  final QuestionSelectionMode selectionMode;
  final String? difficulty;
  final int? topicId;
  final String? topic;
  final String? subTopic;
  final String? classification;
  final int? points;
  final List<String> sourceIds;
  final bool requiresImage;
  final String? countryCode;
  final String? languageCode;
  final Map<String, dynamic>? translations;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questionNumber': questionNumber,
      'drivingClassId': drivingClassId,
      if (originalQuestionId != null) 'originalQuestionId': originalQuestionId,
      if (learningUnitId != null) 'learningUnitId': learningUnitId,
      'text': text,
      if (textDe != null) 'textDe': textDe,
      if (textEn != null) 'textEn': textEn,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      'options': options.map((o) => o.toJson()).toList(),
      if (selectionMode != QuestionSelectionMode.unknown)
        'selectionMode': selectionMode.name,
      if (difficulty != null) 'difficulty': difficulty,
      if (topicId != null) 'topicId': topicId,
      if (topic != null) 'topic': topic,
      if (subTopic != null) 'subTopic': subTopic,
      if (classification != null) 'classification': classification,
      if (points != null) 'points': points,
      if (sourceIds.isNotEmpty) 'sourceIds': sourceIds,
      if (requiresImage) 'requiresImage': requiresImage,
      if (countryCode != null) 'countryCode': countryCode,
      if (languageCode != null) 'languageCode': languageCode,
      if (translations != null) 'translations': translations,
      if (metadata != null) 'metadata': metadata,
    };
  }

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      questionNumber: json['questionNumber'] as int,
      drivingClassId: json['drivingClassId'] as String,
      originalQuestionId: json['originalQuestionId'] as String?,
      learningUnitId: json['learningUnitId'] as String?,
      text: json['text'] as String,
      textDe: json['textDe'] as String?,
      textEn: json['textEn'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      options:
          (json['options'] as List<dynamic>?)
              ?.map(
                (o) => QuestionAnswerOption.fromJson(o as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      selectionMode: QuestionSelectionMode.fromString(
        json['selectionMode'] as String?,
      ),
      difficulty: json['difficulty'] as String?,
      topicId: (json['topicId'] as num?)?.toInt(),
      topic: json['topic'] as String?,
      subTopic: json['subTopic'] as String?,
      classification: json['classification'] as String?,
      points: (json['points'] as num?)?.toInt(),
      sourceIds:
          (json['sourceIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      requiresImage: json['requiresImage'] as bool? ?? false,
      countryCode: json['countryCode'] as String?,
      languageCode: json['languageCode'] as String?,
      translations: json['translations'] as Map<String, dynamic>?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          questionNumber == other.questionNumber &&
          drivingClassId == other.drivingClassId &&
          originalQuestionId == other.originalQuestionId &&
          learningUnitId == other.learningUnitId &&
          text == other.text &&
          textDe == other.textDe &&
          textEn == other.textEn &&
          mediaUrl == other.mediaUrl &&
          selectionMode == other.selectionMode &&
          difficulty == other.difficulty &&
          topicId == other.topicId &&
          topic == other.topic &&
          subTopic == other.subTopic &&
          classification == other.classification &&
          points == other.points &&
          requiresImage == other.requiresImage &&
          countryCode == other.countryCode &&
          languageCode == other.languageCode;

  @override
  int get hashCode => Object.hash(
    id,
    questionNumber,
    drivingClassId,
    originalQuestionId,
    learningUnitId,
    text,
    textDe,
    textEn,
    mediaUrl,
    selectionMode,
    difficulty,
    topicId,
    topic,
    subTopic,
    classification,
    points,
    requiresImage,
    countryCode,
    languageCode,
  );
}
