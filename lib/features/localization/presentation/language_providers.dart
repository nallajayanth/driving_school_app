import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../authentication/presentation/auth_providers.dart';
import '../domain/app_language.dart';

const String _prefLanguageKey = 'powerdrive_user_preferred_language';

/// Manages the application language preference across sessions and user accounts.
class LanguagePreferenceNotifier extends Notifier<AppLanguage> {
  static AppLanguage? _cachedLanguage;
  bool _userExplicitlySet = false;

  @visibleForTesting
  static void resetCacheForTesting() {
    _cachedLanguage = null;
  }

  @override
  AppLanguage build() {
    if (_cachedLanguage != null) {
      _hydrateFromPreferences();
      return _cachedLanguage!;
    }

    final userLang = ref.read(currentUserProvider).value?.preferredLanguage;
    final initial = AppLanguage.fromCode(userLang);
    _cachedLanguage = initial;

    _hydrateFromPreferences();

    ref.listen(currentUserProvider, (previous, next) {
      final user = next.value;
      if (user == null) return;
      if (!_userExplicitlySet) {
        final newLang = user.preferredLanguage;
        if (newLang.isNotEmpty) {
          final lang = AppLanguage.fromCode(newLang);
          if (state != lang) {
            _cachedLanguage = lang;
            state = lang;
          }
        }
      } else if (previous?.value?.id != user.id &&
          user.preferredLanguage != state.code) {
        // Persist pre-login language selection to the authenticated user's profile
        ref.read(currentUserProvider.notifier).changeLanguage(state.code);
      }
    });

    return initial;
  }

  Future<void> _hydrateFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefLanguageKey);
      if (savedCode != null && savedCode.isNotEmpty) {
        final language = AppLanguage.fromCode(savedCode);
        if (!_userExplicitlySet) {
          _cachedLanguage = language;
          if (state != language) {
            state = language;
          }
        }
      }
    } catch (_) {
      // SharedPreferences unavailable (e.g. test environments without mock channels)
    }
  }

  /// Updates language preference in-memory, persists to SharedPreferences,
  /// and synchronizes with the Firebase user profile if logged in.
  Future<void> setLanguage(AppLanguage language) async {
    _userExplicitlySet = true;
    _cachedLanguage = language;
    state = language;

    // Persist to local storage
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefLanguageKey, language.code);
    } catch (_) {}

    // Synchronize to authenticated user profile
    try {
      final user = ref.read(currentUserProvider).value;
      if (user != null && user.preferredLanguage != language.code) {
        await ref.read(currentUserProvider.notifier).changeLanguage(language.code);
      }
    } catch (_) {}
  }
}

/// Provider exposing the current active language preference.
final languagePreferenceProvider =
    NotifierProvider<LanguagePreferenceNotifier, AppLanguage>(() {
  return LanguagePreferenceNotifier();
});
