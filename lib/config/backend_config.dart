import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralise la configuration de l'URL du backend IA.
///
/// Par défaut :
/// - Android (émulateur) ➜ http://10.0.2.2:8000
/// - Autres plateformes ➜ http://localhost:8000
///
/// Il est possible de surcharger cette valeur via [configureBaseUrl]
/// ou avec un `--dart-define=AI_BACKEND_URL=...` lors du build.
class BackendConfig {
  BackendConfig._();

  static String? _overriddenBaseUrl;
  static const String _prefsKey = 'ai_backend_url';

  static const String _defaultLocalhost = 'http://localhost:8000';
  static const String _androidEmulatorLoopback = 'http://10.0.2.2:8000';

  /// Définit une URL personnalisée pour toutes les requêtes IA.
  static void configureBaseUrl(String? url) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _overriddenBaseUrl = null;
      return;
    }

    final sanitized = _sanitizeUrl(trimmed);
    _overriddenBaseUrl = sanitized;
  }

  /// Retourne l'URL à utiliser en tenant compte de la plateforme.
  static String resolveBaseUrl([String? candidate]) {
    final custom = candidate?.trim();
    if (custom != null && custom.isNotEmpty) {
      return _sanitizeUrl(custom);
    }
    if (_overriddenBaseUrl != null && _overriddenBaseUrl!.isNotEmpty) {
      return _overriddenBaseUrl!;
    }
    if (kIsWeb) {
      return _defaultLocalhost;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _androidEmulatorLoopback;
      default:
        return _defaultLocalhost;
    }
  }

  static String currentBaseUrl() => resolveBaseUrl();

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    configureBaseUrl(saved);
  }

  static Future<void> persistBaseUrl(String? url) async {
    configureBaseUrl(url);
    final prefs = await SharedPreferences.getInstance();
    if (_overriddenBaseUrl != null) {
      await prefs.setString(_prefsKey, _overriddenBaseUrl!);
    } else {
      await prefs.remove(_prefsKey);
    }
  }

  static String _sanitizeUrl(String value) {
    var normalized = value.trim();
    if (!normalized.startsWith('http://') && !normalized.startsWith('https://')) {
      normalized = 'http://$normalized';
    }
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }
}
