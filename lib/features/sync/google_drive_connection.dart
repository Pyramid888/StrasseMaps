import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:strasse/core/config/app_config.dart';
import 'package:strasse/core/storage/secure_store.dart';

/// Résultat de la connexion Google. Le jeton d'accès reste éphémère.
class GoogleAccountConnectionResult {
  const GoogleAccountConnectionResult({required this.email, required this.idToken, required this.accessToken});
  final String email;
  final String idToken;
  final String accessToken;
}

/// Authentification Google OpenID Connect pour le compte Strasse.
class GoogleAccountConnection {
  GoogleAccountConnection({required this.config, required this.secure});

  static Future<void>? _initialization;

  final AppConfig config;
  final SecureStore secure;

  bool get configured {
    if (config.googleWebClientId.trim().isEmpty) return false;
    if (Platform.isIOS &&
        (config.googleIosClientId.trim().isEmpty ||
            config.googleIosReversedClientId.trim().isEmpty)) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  Future<void> _initialize() {
    if (!configured) {
      throw Exception(
        'Google n’est pas encore configuré. Ajoutez le Client ID Web et, pour iOS, les Client ID iOS et identifiant inversé dans la configuration de compilation.',
      );
    }
    return _initialization ??= GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS ? config.googleIosClientId.trim() : null,
      serverClientId: config.googleWebClientId.trim(),
    );
  }

  /// Ouvre le sélecteur Google et renvoie le jeton OpenID Connect.
  Future<GoogleAccountConnectionResult> connect() async {
    await _initialize();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw Exception('La connexion Google native n’est pas disponible sur cette plateforme.');
    }
    final account = await GoogleSignIn.instance.authenticate();
    final authentication = account.authentication;
    final idToken = authentication.idToken?.trim() ?? '';
    if (idToken.isEmpty) throw Exception('Google n’a pas fourni de jeton OpenID Connect. Vérifiez le Client ID Web et le Client ID iOS/Android.');
    final authorization = await account.authorizationClient.authorizeScopes(const ['email', 'profile']);
    final accessToken = authorization.accessToken.trim();
    if (accessToken.isEmpty) throw Exception('Google n’a pas fourni de jeton d’accès pour valider la connexion auprès de Supabase.');
    await secure.saveGoogleAccount(email: account.email, id: account.id);
    return GoogleAccountConnectionResult(email: account.email, idToken: idToken, accessToken: accessToken);
  }

  /// Déconnecte Google et efface l'identité Google locale.
  Future<void> disconnect() async {
    await _initialize();
    await GoogleSignIn.instance.disconnect();
    await secure.clearGoogleAccount();
  }
}
