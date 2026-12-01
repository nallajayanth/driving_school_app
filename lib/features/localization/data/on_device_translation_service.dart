import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../learning/domain/question.dart';

/// Bundle containing translated question text and option texts.
class QuestionTranslationBundle {
  const QuestionTranslationBundle({
    required this.questionId,
    required this.questionText,
    required this.options,
    this.isMachineTranslated = true,
  });

  final String questionId;
  final String questionText;
  final Map<String, String> options; // Key: option.id ('A', 'B', etc.), Value: translated text
  final bool isMachineTranslated;
}

/// Abstract contract for the translation service to allow mocking in unit tests.
abstract class ITranslationService {
  Future<bool> isModelDownloaded(TranslateLanguage language);
  Future<bool> downloadModel(TranslateLanguage language, {bool isWifiRequired = false});
  Future<String?> translateText(
    String text, {
    required TranslateLanguage from,
    required TranslateLanguage to,
  });
  Future<QuestionTranslationBundle?> translateQuestion({
    required Question question,
    required TranslateLanguage from,
    required TranslateLanguage to,
  });
  void dispose();
}

/// Robust on-device translation service powered by Google ML Kit.
///
/// Features:
/// - In-memory and SharedPreferences two-tier caching to prevent repeated translation.
/// - Graceful fallback on unsupported platforms / unit tests / offline without model.
/// - Model management checking and downloading.
class OnDeviceTranslationService implements ITranslationService {
  OnDeviceTranslationService({
    SharedPreferences? prefs,
    OnDeviceTranslatorModelManager? modelManager,
  })  : _modelManager = modelManager ?? OnDeviceTranslatorModelManager() {
    _prefs = prefs;
  }

  SharedPreferences? _prefs;
  final OnDeviceTranslatorModelManager _modelManager;

  // In-memory cache for fast lookups during active session
  final Map<String, String> _memoryCache = {};

  // Active translators cache to reuse channel instances
  final Map<String, OnDeviceTranslator> _translators = {};

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  String _cacheKey(String text, TranslateLanguage from, TranslateLanguage to) {
    return 'mlkit_trans_${from.bcpCode}_${to.bcpCode}_${text.hashCode}';
  }

  @override
  Future<bool> isModelDownloaded(TranslateLanguage language) async {
    try {
      return await _modelManager.isModelDownloaded(language.bcpCode);
    } on MissingPluginException {
      debugPrint('[TranslationService] MissingPluginException: On-device ML Kit unavailable on this platform.');
      return false;
    } on PlatformException catch (e) {
      debugPrint('[TranslationService] PlatformException checking model: $e');
      return false;
    } catch (e) {
      debugPrint('[TranslationService] Error checking model: $e');
      return false;
    }
  }

  @override
  Future<bool> downloadModel(TranslateLanguage language, {bool isWifiRequired = false}) async {
    try {
      return await _modelManager.downloadModel(
        language.bcpCode,
        isWifiRequired: isWifiRequired,
      );
    } on MissingPluginException {
      debugPrint('[TranslationService] MissingPluginException: Cannot download model on current platform.');
      return false;
    } on PlatformException catch (e) {
      debugPrint('[TranslationService] PlatformException downloading model: $e');
      return false;
    } catch (e) {
      debugPrint('[TranslationService] Error downloading model: $e');
      return false;
    }
  }

  OnDeviceTranslator _getTranslator(TranslateLanguage from, TranslateLanguage to) {
    final key = '${from.bcpCode}_${to.bcpCode}';
    if (!_translators.containsKey(key)) {
      _translators[key] = OnDeviceTranslator(
        sourceLanguage: from,
        targetLanguage: to,
      );
    }
    return _translators[key]!;
  }

  @override
  Future<String?> translateText(
    String text, {
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return text;

    final key = _cacheKey(clean, from, to);

    // 1. Check in-memory cache
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }

    // 2. Check SharedPreferences persistent cache
    try {
      final prefs = await _getPrefs();
      final cached = prefs.getString(key);
      if (cached != null && cached.isNotEmpty) {
        _memoryCache[key] = cached;
        return cached;
      }
    } catch (e) {
      debugPrint('[TranslationService] Error reading cache: $e');
    }

    // 3. Perform ML Kit on-device translation
    try {
      final translator = _getTranslator(from, to);
      final translated = await translator.translateText(clean);

      if (translated.isNotEmpty) {
        // Cache result
        _memoryCache[key] = translated;
        try {
          final prefs = await _getPrefs();
          await prefs.setString(key, translated);
        } catch (_) {}
        return translated;
      }
    } on MissingPluginException {
      debugPrint('[TranslationService] On-device translation unavailable on this target.');
      return null;
    } on PlatformException catch (e) {
      debugPrint('[TranslationService] Translation failed: $e');
      return null;
    } catch (e) {
      debugPrint('[TranslationService] Unexpected translation error: $e');
      return null;
    }

    return null;
  }

  @override
  Future<QuestionTranslationBundle?> translateQuestion({
    required Question question,
    required TranslateLanguage from,
    required TranslateLanguage to,
  }) async {
    try {
      // Determine source text (original Austrian German)
      final sourceQuestionText = question.textDe != null && question.textDe!.trim().isNotEmpty
          ? question.textDe!.trim()
          : question.text.trim();

      // Translate question statement
      final translatedQuestion = await translateText(
        sourceQuestionText,
        from: from,
        to: to,
      );

      if (translatedQuestion == null) return null;

      // Translate each answer option in parallel
      final Map<String, String> translatedOptions = {};
      final futures = question.options.map((opt) async {
        final optSource = opt.textDe != null && opt.textDe!.trim().isNotEmpty
            ? opt.textDe!.trim()
            : opt.text.trim();

        final translatedOpt = await translateText(
          optSource,
          from: from,
          to: to,
        );

        if (translatedOpt != null) {
          translatedOptions[opt.id] = translatedOpt;
        } else {
          translatedOptions[opt.id] = optSource;
        }
      });

      await Future.wait(futures);

      return QuestionTranslationBundle(
        questionId: question.id,
        questionText: translatedQuestion,
        options: translatedOptions,
        isMachineTranslated: true,
      );
    } catch (e) {
      debugPrint('[TranslationService] Error translating question bundle: $e');
      return null;
    }
  }

  @override
  void dispose() {
    for (final translator in _translators.values) {
      translator.close().catchError((_) {});
    }
    _translators.clear();
  }
}
