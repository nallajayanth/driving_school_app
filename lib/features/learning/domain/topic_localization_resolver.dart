import '../../localization/domain/app_language.dart';

/// Metadata entry for an official Austrian BMK driving theory topic.
class AustrianTopicMetadata {
  const AustrianTopicMetadata({
    required this.topicId,
    required this.moduleCode,
    required this.categoryDe,
    required this.categoryEn,
    required this.subTopicDe,
    required this.subTopicEn,
  });

  final int topicId;
  final String moduleCode;
  final String categoryDe;
  final String categoryEn;
  final String subTopicDe;
  final String subTopicEn;
}

/// Centralized, deterministic localization resolver for Austrian BMK topics,
/// categories, sub-topics, and classifications across Learning, Progress, and
/// Question views.
///
/// Official legal terminology stays authoritative German when [AppLanguage.german]
/// is active, while [AppLanguage.english] renders clean, human-verified English
/// translations for all 22 official syllabus topics (17 GW + 5 B), 19 categories,
/// and question classifications without network latency or machine-translation noise.
class TopicLocalizationResolver {
  TopicLocalizationResolver._();

  /// Complete official Austrian BMK topic catalogue (GW Topics 1–17 & Class B 50–54).
  static const Map<int, AustrianTopicMetadata> topicsById = {
    1: AustrianTopicMetadata(
      topicId: 1,
      moduleCode: 'GW',
      categoryDe: 'Verkehrszeichen',
      categoryEn: 'Traffic Signs',
      subTopicDe: 'Gefahrenzeichen',
      subTopicEn: 'Danger Warning Signs',
    ),
    2: AustrianTopicMetadata(
      topicId: 2,
      moduleCode: 'GW',
      categoryDe: 'Verkehrszeichen',
      categoryEn: 'Traffic Signs',
      subTopicDe: 'Verbotszeichen',
      subTopicEn: 'Prohibitory Signs',
    ),
    3: AustrianTopicMetadata(
      topicId: 3,
      moduleCode: 'GW',
      categoryDe: 'Verkehrszeichen',
      categoryEn: 'Traffic Signs',
      subTopicDe: 'Gebotszeichen, Vorrangzeichen',
      subTopicEn: 'Mandatory and Priority Signs',
    ),
    4: AustrianTopicMetadata(
      topicId: 4,
      moduleCode: 'GW',
      categoryDe: 'Verkehrszeichen',
      categoryEn: 'Traffic Signs',
      subTopicDe: 'Hinweiszeichen',
      subTopicEn: 'Information Signs',
    ),
    5: AustrianTopicMetadata(
      topicId: 5,
      moduleCode: 'GW',
      categoryDe: 'Vorrang',
      categoryEn: 'Right of Way',
      subTopicDe: 'Vorrang',
      subTopicEn: 'Right of Way',
    ),
    6: AustrianTopicMetadata(
      topicId: 6,
      moduleCode: 'GW',
      categoryDe: 'Partnerkunde',
      categoryEn: 'Road User Interactions',
      subTopicDe: 'Partnerkunde',
      subTopicEn: 'Interactions with Road Users',
    ),
    7: AustrianTopicMetadata(
      topicId: 7,
      moduleCode: 'GW',
      categoryDe: 'Fahrtauglichkeit',
      categoryEn: 'Fitness to Drive',
      subTopicDe: 'Fahrtauglichkeit, Gefahrenlehre',
      subTopicEn: 'Fitness to Drive & Hazard Theory',
    ),
    8: AustrianTopicMetadata(
      topicId: 8,
      moduleCode: 'GW',
      categoryDe: 'Fahrordnung',
      categoryEn: 'Traffic Rules & Tunnels',
      subTopicDe: 'Allgemeine Fahrordnung, Tunnel',
      subTopicEn: 'General Traffic Rules & Tunnels',
    ),
    9: AustrianTopicMetadata(
      topicId: 9,
      moduleCode: 'GW',
      categoryDe: 'Verkehrsräume',
      categoryEn: 'Special Traffic Areas',
      subTopicDe: 'Besondere Verkehrsräume',
      subTopicEn: 'Special Traffic Areas',
    ),
    10: AustrianTopicMetadata(
      topicId: 10,
      moduleCode: 'GW',
      categoryDe: 'Geschwindigkeit',
      categoryEn: 'Driving Speed',
      subTopicDe: 'Wahl der Fahrgeschwindigkeit',
      subTopicEn: 'Choice of Driving Speed',
    ),
    11: AustrianTopicMetadata(
      topicId: 11,
      moduleCode: 'GW',
      categoryDe: 'Halten & Parken',
      categoryEn: 'Stopping & Parking',
      subTopicDe: 'Halten, Parken / Umkehren, Linkszufahren',
      subTopicEn: 'Stopping, Parking & U-Turns',
    ),
    12: AustrianTopicMetadata(
      topicId: 12,
      moduleCode: 'GW',
      categoryDe: 'Geschwindigkeit & Sicht',
      categoryEn: 'Speed & Visibility',
      subTopicDe: 'Fahrgeschwindigkeit und Sichtweite',
      subTopicEn: 'Speed and Sight Distance',
    ),
    13: AustrianTopicMetadata(
      topicId: 13,
      moduleCode: 'GW',
      categoryDe: 'Überholen',
      categoryEn: 'Overtaking',
      subTopicDe: 'Überholen',
      subTopicEn: 'Overtaking',
    ),
    14: AustrianTopicMetadata(
      topicId: 14,
      moduleCode: 'GW',
      categoryDe: 'Verkehrsbewegung',
      categoryEn: 'Moving in Traffic',
      subTopicDe: 'Bewegen im Verkehr',
      subTopicEn: 'Moving in Traffic',
    ),
    15: AustrianTopicMetadata(
      topicId: 15,
      moduleCode: 'GW',
      categoryDe: 'Recht & Pflichten',
      categoryEn: 'Rights & Duties',
      subTopicDe: 'Lenkerpflichten, Vormerkungen, Unfall',
      subTopicEn: 'Driver Duties, Points System & Accidents',
    ),
    16: AustrianTopicMetadata(
      topicId: 16,
      moduleCode: 'GW',
      categoryDe: 'Eisenbahnkreuzungen',
      categoryEn: 'Level Crossings',
      subTopicDe: 'Eisenbahnkreuzungen',
      subTopicEn: 'Level Crossings',
    ),
    17: AustrianTopicMetadata(
      topicId: 17,
      moduleCode: 'GW',
      categoryDe: 'Kreuzungen',
      categoryEn: 'Intersections',
      subTopicDe: 'Geregelte Kreuzungen',
      subTopicEn: 'Controlled Intersections',
    ),
    50: AustrianTopicMetadata(
      topicId: 50,
      moduleCode: 'B',
      categoryDe: 'Rechtsvorschriften',
      categoryEn: 'Legal Regulations',
      subTopicDe: 'B - Rechtsvorschriften',
      subTopicEn: 'Class B - Legal Regulations',
    ),
    51: AustrianTopicMetadata(
      topicId: 51,
      moduleCode: 'B',
      categoryDe: 'Beförderung & Ladung',
      categoryEn: 'Transport & Cargo',
      subTopicDe: 'B - Personenbeförderung, Ladung, Anhänger',
      subTopicEn: 'Class B - Passenger Transport, Cargo & Trailers',
    ),
    52: AustrianTopicMetadata(
      topicId: 52,
      moduleCode: 'B',
      categoryDe: 'Fahrzeugtechnik',
      categoryEn: 'Vehicle Technology',
      subTopicDe: 'B - Fahrzeugtechnik, Winterbetrieb',
      subTopicEn: 'Class B - Vehicle Technology & Winter Driving',
    ),
    53: AustrianTopicMetadata(
      topicId: 53,
      moduleCode: 'B',
      categoryDe: 'Gefahrenlehre & Pannen',
      categoryEn: 'Hazards & Breakdowns',
      subTopicDe: 'B - Gefahrenlehre, Antriebe, Pannen',
      subTopicEn: 'Class B - Hazard Theory, Powertrains & Breakdowns',
    ),
    54: AustrianTopicMetadata(
      topicId: 54,
      moduleCode: 'B',
      categoryDe: 'Fahrdynamik',
      categoryEn: 'Driving Dynamics',
      subTopicDe: 'B - Fahrdynamik, Bremsanlage',
      subTopicEn: 'Class B - Driving Dynamics & Braking Systems',
    ),
  };

  /// Normalized lowercase German phrase -> verified English label covering all
  /// syllabus categories, sub-topics, classifications, and generic placeholders.
  static final Map<String, String> _germanToEnglish = {
    for (final entry in topicsById.values) ...{
      _normalize(entry.categoryDe): entry.categoryEn,
      _normalize(entry.subTopicDe): entry.subTopicEn,
    },
    'hauptfrage': 'Main Question',
    'zusatzfrage': 'Additional Question',
    'grundwissen': 'General Knowledge',
    'allgemein': 'General',
    'general': 'General',
    'verkehrsregeln': 'Traffic Rules',
    'vorfahrtsregeln': 'Right of Way Rules',
    'sicherheitsabstand': 'Safety Distance',
    'alkohol & drogen': 'Alcohol & Drugs',
  };

  static final Map<String, int> _subTopicToId = {
    for (final entry in topicsById.values) _normalize(entry.subTopicDe): entry.topicId,
    for (final entry in topicsById.values) _normalize(entry.subTopicEn): entry.topicId,
  };

  static String _normalize(String value) {
    return value.trim().replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  /// Formats snake_case backend keys (e.g. "traffic_signs") into readable title case.
  static String formatTitleKey(String rawKey) {
    final trimmed = rawKey.trim();
    if (trimmed.isEmpty) return trimmed;
    if (!trimmed.contains('_')) return trimmed;
    return trimmed
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Extracts numeric `topicId` from synthetic unit IDs such as `"unit_gw_1"` or `"topic_13"`.
  static int? extractTopicIdFromUnitId(String? unitId) {
    if (unitId == null || unitId.trim().isEmpty) return null;
    final match = RegExp(r'(?:^|_)(\d+)$').firstMatch(unitId.trim());
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  /// Infers an official Austrian [topicId] from [subTopic] (or unique single-subtopic [topic]).
  static int? inferTopicId({String? subTopic, String? topic}) {
    if (subTopic != null && subTopic.trim().isNotEmpty) {
      final matched = _subTopicToId[_normalize(subTopic)];
      if (matched != null) return matched;
    }
    if (topic != null && topic.trim().isNotEmpty) {
      final normalizedTopic = _normalize(topic);
      final matchedBySub = _subTopicToId[normalizedTopic];
      if (matchedBySub != null) return matchedBySub;
    }
    return null;
  }

  /// Resolves the localized parent category label (e.g. "Traffic Signs" vs "Verkehrszeichen").
  static String resolveCategory(
    String? rawCategory, {
    int? topicId,
    required AppLanguage language,
  }) {
    if (topicId != null && topicsById.containsKey(topicId)) {
      final meta = topicsById[topicId]!;
      return language == AppLanguage.english ? meta.categoryEn : meta.categoryDe;
    }

    final clean = formatTitleKey(rawCategory ?? '');
    if (clean.isEmpty) {
      return language == AppLanguage.english ? 'General' : 'Allgemein';
    }

    if (language == AppLanguage.german) {
      return clean;
    }

    return _germanToEnglish[_normalize(clean)] ?? clean;
  }

  /// Resolves the localized specific topic / unit title (e.g. "Danger Warning Signs" vs "Gefahrenzeichen").
  static String resolveSubTopic(
    String? rawSubTopic, {
    int? topicId,
    String? fallbackTopic,
    required AppLanguage language,
  }) {
    final effectiveTopicId =
        topicId ?? inferTopicId(subTopic: rawSubTopic, topic: fallbackTopic);

    if (effectiveTopicId != null && topicsById.containsKey(effectiveTopicId)) {
      final meta = topicsById[effectiveTopicId]!;
      return language == AppLanguage.english ? meta.subTopicEn : meta.subTopicDe;
    }

    final raw = (rawSubTopic != null && rawSubTopic.trim().isNotEmpty)
        ? rawSubTopic
        : (fallbackTopic ?? '');
    final clean = formatTitleKey(raw);
    if (clean.isEmpty) {
      return language == AppLanguage.english ? 'General' : 'Allgemein';
    }

    if (language == AppLanguage.german) {
      return clean;
    }

    return _germanToEnglish[_normalize(clean)] ?? clean;
  }

  /// Resolves a single topic or category display label (used in Progress breakdowns,
  /// Question cards, Bookmarks, and Recent Activity rows).
  static String resolveTopicName(
    String? rawTopic, {
    int? topicId,
    required AppLanguage language,
  }) {
    final raw = rawTopic?.trim() ?? '';
    final normalizedRaw = _normalize(raw);

    if (raw.isEmpty) {
      if (topicId != null && topicsById.containsKey(topicId)) {
        final meta = topicsById[topicId]!;
        return language == AppLanguage.english ? meta.categoryEn : meta.categoryDe;
      }
      return language == AppLanguage.english ? 'General' : 'Allgemein';
    }

    if (language == AppLanguage.german) {
      return formatTitleKey(raw);
    }

    final direct = _germanToEnglish[normalizedRaw];
    if (direct != null) return direct;

    if (topicId != null && topicsById.containsKey(topicId)) {
      final meta = topicsById[topicId]!;
      if (_normalize(meta.subTopicDe) == normalizedRaw) {
        return meta.subTopicEn;
      }
      if (_normalize(meta.categoryDe) == normalizedRaw) {
        return meta.categoryEn;
      }
    }

    return formatTitleKey(raw);
  }

  /// Resolves question classification pill (e.g. "Hauptfrage" -> "Main Question").
  static String resolveClassification(
    String? rawClassification, {
    required AppLanguage language,
  }) {
    final clean = rawClassification?.trim() ?? '';
    if (clean.isEmpty) return clean;
    if (language == AppLanguage.german) return clean;
    return _germanToEnglish[_normalize(clean)] ?? clean;
  }
}
