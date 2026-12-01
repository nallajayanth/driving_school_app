import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import '../domain/app_language.dart';
import '../data/on_device_translation_service.dart';
import '../../learning/domain/question.dart';
import '../../learning/domain/question_localization_resolver.dart';
import 'language_providers.dart';

/// Provider for the singleton ITranslationService.
final translationServiceProvider = Provider<ITranslationService>((ref) {
  final service = OnDeviceTranslationService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

/// Per-question user override: map of question ID to whether the user forced "Show Original".
class QuestionShowOriginalNotifier extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  void toggle(String questionId) {
    final current = state[questionId] ?? false;
    state = {...state, questionId: !current};
  }

  void setShowOriginal(String questionId, bool showOriginal) {
    state = {...state, questionId: showOriginal};
  }
}

final questionShowOriginalMapProvider =
    NotifierProvider<QuestionShowOriginalNotifier, Map<String, bool>>(
  () => QuestionShowOriginalNotifier(),
);

final questionShowOriginalProvider =
    Provider.family<bool, String>((ref, questionId) {
  final map = ref.watch(questionShowOriginalMapProvider);
  return map[questionId] ?? false;
});

/// Asynchronously resolves an on-device translation bundle for a question when English is selected
/// and no genuine static English translation exists in the database.
final questionDynamicTranslationProvider =
    FutureProvider.family<QuestionTranslationBundle?, Question>((ref, question) async {
  final currentLanguage = ref.watch(languagePreferenceProvider);

  // If user selected German, no translation needed
  if (currentLanguage == AppLanguage.german) {
    return null;
  }

  // If the question already has an authentic human translation, no machine translation needed
  if (QuestionLocalizationResolver.hasGenuineEnglishTranslation(question)) {
    return null;
  }

  final translationService = ref.watch(translationServiceProvider);

  // Translate on-the-fly from German to English
  return await translationService.translateQuestion(
    question: question,
    from: TranslateLanguage.german,
    to: TranslateLanguage.english,
  );
});

/// Model download state for German-English translation.
enum ModelDownloadStatus { idle, checking, downloading, ready, error }

class ModelDownloadState {
  const ModelDownloadState({
    this.status = ModelDownloadStatus.idle,
    this.progressMessage,
    this.errorMessage,
  });

  final ModelDownloadStatus status;
  final String? progressMessage;
  final String? errorMessage;

  bool get isReady => status == ModelDownloadStatus.ready;
  bool get isDownloading => status == ModelDownloadStatus.downloading;
}

final modelDownloadStateProvider =
    NotifierProvider<ModelDownloadNotifier, ModelDownloadState>(
  () => ModelDownloadNotifier(),
);

class ModelDownloadNotifier extends Notifier<ModelDownloadState> {
  @override
  ModelDownloadState build() => const ModelDownloadState();

  Future<void> ensureGermanModelReady() async {
    final service = ref.read(translationServiceProvider);

    state = const ModelDownloadState(
      status: ModelDownloadStatus.checking,
      progressMessage: 'Checking language model...',
    );

    final isDownloaded = await service.isModelDownloaded(TranslateLanguage.german);
    if (isDownloaded) {
      state = const ModelDownloadState(status: ModelDownloadStatus.ready);
      return;
    }

    state = const ModelDownloadState(
      status: ModelDownloadStatus.downloading,
      progressMessage: 'Downloading German-English translation model...',
    );

    final success = await service.downloadModel(TranslateLanguage.german);
    if (success) {
      state = const ModelDownloadState(status: ModelDownloadStatus.ready);
    } else {
      state = const ModelDownloadState(
        status: ModelDownloadStatus.error,
        errorMessage: 'Could not download translation model. Showing German fallback.',
      );
    }
  }
}
