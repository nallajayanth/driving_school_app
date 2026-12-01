import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

/// DTO representing media metadata in Firestore question documents.
class FirestoreMediaDto {
  static const String defaultBucket = 'question-images';
  static const String supabaseStorageBaseUrl =
      'https://xumtxxuclvemggrjpxwz.supabase.co/storage/v1/object/public';

  const FirestoreMediaDto({
    this.provider,
    this.bucket,
    this.storagePath,
    this.url,
    this.type,
    this.width,
    this.height,
    this.aspectRatio,
  });

  final String? provider;
  final String? bucket;
  final String? storagePath;
  final String? url;
  final String? type;
  final int? width;
  final int? height;
  final double? aspectRatio;

  /// Resolves the full public HTTPS URL for this media item.
  ///
  /// - Returns [url] directly if it is already a full HTTPS/HTTP URL.
  /// - Otherwise, constructs the public Supabase storage CDN URL using [bucket] and [storagePath].
  /// - Returns null if neither [url] nor a non-empty [storagePath] is present.
  String? get resolvedPublicUrl {
    if (url != null && url!.trim().startsWith('http')) {
      return url!.trim();
    }
    final cleanPath = storagePath?.trim();
    if (cleanPath == null || cleanPath.isEmpty) {
      return null;
    }
    final targetBucket = (bucket != null && bucket!.trim().isNotEmpty)
        ? bucket!.trim()
        : defaultBucket;
    return '$supabaseStorageBaseUrl/$targetBucket/$cleanPath';
  }

  Map<String, dynamic> toJson() {
    return {
      if (provider != null) 'provider': provider,
      if (bucket != null) 'bucket': bucket,
      if (storagePath != null) 'storagePath': storagePath,
      if (url != null) 'url': url,
      if (type != null) 'type': type,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (aspectRatio != null) 'aspectRatio': aspectRatio,
    };
  }

  factory FirestoreMediaDto.fromJson(dynamic json) {
    if (json == null) return const FirestoreMediaDto();
    if (json is String) {
      return FirestoreMediaDto(url: json);
    }
    if (json is Map<String, dynamic>) {
      return FirestoreMediaDto(
        provider: json['provider'] as String?,
        bucket: json['bucket'] as String?,
        storagePath: json['storagePath'] as String?,
        url: json['url'] as String?,
        type: json['type'] as String?,
        width: (json['width'] as num?)?.toInt(),
        height: (json['height'] as num?)?.toInt(),
        aspectRatio: (json['aspectRatio'] as num?)?.toDouble(),
      );
    }
    if (json is Map) {
      return FirestoreMediaDto.fromJson(Map<String, dynamic>.from(json));
    }
    return const FirestoreMediaDto();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FirestoreMediaDto &&
          runtimeType == other.runtimeType &&
          provider == other.provider &&
          bucket == other.bucket &&
          storagePath == other.storagePath &&
          url == other.url &&
          type == other.type &&
          width == other.width &&
          height == other.height &&
          aspectRatio == other.aspectRatio;

  @override
  int get hashCode => Object.hash(
    provider,
    bucket,
    storagePath,
    url,
    type,
    width,
    height,
    aspectRatio,
  );
}

/// DTO representing an answer option in public Firestore question documents.
///
/// SECURITY NOTICE:
/// This DTO intentionally DOES NOT include any answer key, correctness flag,
/// or explanation. Answer keys reside exclusively in the server-only
/// `answer_keys` collection and must never be loaded by the client.
class FirestoreOptionDto {
  const FirestoreOptionDto({
    required this.id,
    this.originalOptionId,
    required this.text,
    this.textDe,
    this.textEn,
  });

  final String id;
  final String? originalOptionId;
  final String text;
  final String? textDe;
  final String? textEn;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (originalOptionId != null) 'originalOptionId': originalOptionId,
      'text': text,
      if (textDe != null) 'textDe': textDe,
      if (textEn != null) 'textEn': textEn,
    };
  }

  factory FirestoreOptionDto.fromJson(Map<String, dynamic> json) {
    return FirestoreOptionDto(
      id: (json['id'] as String?)?.trim() ?? '',
      originalOptionId: json['originalOptionId'] as String?,
      text: (json['text'] as String?)?.trim() ?? '',
      textDe: json['textDe'] as String?,
      textEn: json['textEn'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FirestoreOptionDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          originalOptionId == other.originalOptionId &&
          text == other.text &&
          textDe == other.textDe &&
          textEn == other.textEn;

  @override
  int get hashCode => Object.hash(id, originalOptionId, text, textDe, textEn);
}

/// DTO representing a document from the public Firestore `questions` collection.
///
/// Follows the canonical schema of the Austrian driving theory catalogue.
class FirestoreQuestionDto {
  const FirestoreQuestionDto({
    required this.id,
    this.originalQuestionId,
    this.questionNumber,
    this.countryCode = 'AT',
    this.countryName = 'Austria',
    this.moduleCode,
    this.licenceCategory,
    this.languageCode = 'en',
    this.topicId,
    this.topic,
    this.subTopic,
    this.classification,
    this.points,
    required this.questionText,
    this.questionTextDe,
    this.questionTextEn,
    this.questionType,
    this.selectionMode,
    this.options = const [],
    this.difficulty,
    this.isActive = true,
    this.contentType,
    this.requiresImage = false,
    this.media,
    this.sourceIds = const [],
    this.translations,
    this.metadata,
    this.version = 1,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? originalQuestionId;
  final int? questionNumber;
  final String? countryCode;
  final String? countryName;
  final String? moduleCode; // e.g. "GW", "B"
  final String? licenceCategory; // e.g. "GENERAL", "B"
  final String? languageCode; // e.g. "en", "de"
  final int? topicId; // e.g. 1..17 for GW, 50..54 for B
  final String? topic; // e.g. "Verkehrszeichen"
  final String? subTopic; // e.g. "Gefahrenzeichen"
  final String? classification; // e.g. "Hauptfrage"
  final int? points; // e.g. 1..5
  final String questionText;
  final String? questionTextDe;
  final String? questionTextEn;
  final String? questionType; // e.g. "multiple_choice"
  final String? selectionMode; // e.g. "multiple", "single"
  final List<FirestoreOptionDto> options;
  final String? difficulty; // e.g. "easy", "medium", "hard"
  final bool isActive;
  final String? contentType;
  final bool requiresImage;
  final FirestoreMediaDto? media;
  final List<String> sourceIds;
  final Map<String, dynamic>? translations;
  final Map<String, dynamic>? metadata;
  final int version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (originalQuestionId != null) 'originalQuestionId': originalQuestionId,
      if (questionNumber != null) 'questionNumber': questionNumber,
      if (countryCode != null) 'countryCode': countryCode,
      if (countryName != null) 'countryName': countryName,
      if (moduleCode != null) 'moduleCode': moduleCode,
      if (licenceCategory != null) 'licenceCategory': licenceCategory,
      if (languageCode != null) 'languageCode': languageCode,
      if (topicId != null) 'topicId': topicId,
      if (topic != null) 'topic': topic,
      if (subTopic != null) 'subTopic': subTopic,
      if (classification != null) 'classification': classification,
      if (points != null) 'points': points,
      'questionText': questionText,
      if (questionTextDe != null) 'questionTextDe': questionTextDe,
      if (questionTextEn != null) 'questionTextEn': questionTextEn,
      if (questionType != null) 'questionType': questionType,
      if (selectionMode != null) 'selectionMode': selectionMode,
      'options': options.map((o) => o.toJson()).toList(),
      if (difficulty != null) 'difficulty': difficulty,
      'isActive': isActive,
      if (contentType != null) 'contentType': contentType,
      'requiresImage': requiresImage,
      'media': media?.toJson(),
      if (sourceIds.isNotEmpty) 'sourceIds': sourceIds,
      if (translations != null) 'translations': translations,
      if (metadata != null) 'metadata': metadata,
      'version': version,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  factory FirestoreQuestionDto.fromJson(
    Map<String, dynamic> json, [
    String? docId,
  ]) {
    final id = (json['id'] as String?)?.trim() ?? docId ?? '';
    final rawOptions = json['options'];
    final List<FirestoreOptionDto> parsedOptions = [];

    if (rawOptions is List) {
      for (final item in rawOptions) {
        if (item is Map<String, dynamic>) {
          parsedOptions.add(FirestoreOptionDto.fromJson(item));
        } else if (item is Map) {
          parsedOptions.add(
            FirestoreOptionDto.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawSources = json['sourceIds'];
    final List<String> parsedSources = [];
    if (rawSources is List) {
      for (final src in rawSources) {
        if (src != null) {
          parsedSources.add(src.toString());
        }
      }
    }

    FirestoreMediaDto? parsedMedia;
    final rawMedia = json['media'];
    if (rawMedia != null) {
      parsedMedia = FirestoreMediaDto.fromJson(rawMedia);
    }

    Map<String, dynamic>? parsedTranslations;
    if (json['translations'] is Map) {
      parsedTranslations = Map<String, dynamic>.from(json['translations'] as Map);
    }

    Map<String, dynamic>? parsedMetadata;
    if (json['metadata'] is Map) {
      parsedMetadata = Map<String, dynamic>.from(json['metadata'] as Map);
    }

    return FirestoreQuestionDto(
      id: id,
      originalQuestionId: json['originalQuestionId'] as String?,
      questionNumber: (json['questionNumber'] as num?)?.toInt(),
      countryCode: json['countryCode'] as String? ?? 'AT',
      countryName: json['countryName'] as String? ?? 'Austria',
      moduleCode: json['moduleCode'] as String?,
      licenceCategory: json['licenceCategory'] as String?,
      languageCode: json['languageCode'] as String? ?? 'en',
      topicId: (json['topicId'] as num?)?.toInt(),
      topic: json['topic'] as String?,
      subTopic: json['subTopic'] as String?,
      classification: json['classification'] as String?,
      points: (json['points'] as num?)?.toInt(),
      questionText: json['questionText'] as String? ?? '',
      questionTextDe: json['questionTextDe'] as String?,
      questionTextEn: json['questionTextEn'] as String?,
      questionType: json['questionType'] as String?,
      selectionMode: json['selectionMode'] as String?,
      options: List.unmodifiable(parsedOptions),
      difficulty: json['difficulty'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
      contentType: json['contentType'] as String?,
      requiresImage: (json['requiresImage'] as bool?) ?? false,
      media: parsedMedia,
      sourceIds: List.unmodifiable(parsedSources),
      translations: parsedTranslations,
      metadata: parsedMetadata,
      version: (json['version'] as num?)?.toInt() ?? 1,
      createdAt: _parseTimestamp(json['createdAt']),
      updatedAt: _parseTimestamp(json['updatedAt']),
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is firestore.Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is Map) {
      final seconds = value['_seconds'] ?? value['seconds'];
      if (seconds is int) {
        final nanos = value['_nanoseconds'] ?? value['nanoseconds'] ?? 0;
        final millis =
            seconds * 1000 + (nanos is int ? (nanos / 1000000).round() : 0);
        return DateTime.fromMillisecondsSinceEpoch(millis);
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FirestoreQuestionDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          originalQuestionId == other.originalQuestionId &&
          questionNumber == other.questionNumber &&
          countryCode == other.countryCode &&
          countryName == other.countryName &&
          moduleCode == other.moduleCode &&
          licenceCategory == other.licenceCategory &&
          languageCode == other.languageCode &&
          topicId == other.topicId &&
          topic == other.topic &&
          subTopic == other.subTopic &&
          classification == other.classification &&
          points == other.points &&
          questionText == other.questionText &&
          questionTextDe == other.questionTextDe &&
          questionTextEn == other.questionTextEn &&
          questionType == other.questionType &&
          selectionMode == other.selectionMode &&
          difficulty == other.difficulty &&
          isActive == other.isActive &&
          contentType == other.contentType &&
          requiresImage == other.requiresImage &&
          media == other.media &&
          version == other.version;

  @override
  int get hashCode => Object.hash(
    id,
    originalQuestionId,
    questionNumber,
    countryCode,
    moduleCode,
    licenceCategory,
    topicId,
    topic,
    subTopic,
    classification,
    points,
    questionText,
    questionType,
    selectionMode,
    difficulty,
    isActive,
    requiresImage,
    media,
    version,
  );
}
