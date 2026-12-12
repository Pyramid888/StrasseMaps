import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:strasse/core/config/app_config.dart';
import 'package:strasse/core/storage/secure_store.dart';

/// Résultat de la connexion Google. Les jetons restent éphémères.
class GoogleAccountConnectionResult {
  const GoogleAccountConnectionResult({required this.email, required this.idToken, required this.accessToken});
  final String email;
  final String idToken;
  final String accessToken;
}

/// Autorisation temporaire pour le dossier privé Strasse dans Google Drive.
class DriveSyncAuthorization {
  const DriveSyncAuthorization({required this.email, required this.accessToken});
  final String email;
  final String accessToken;
}

/// Autorisation Gmail ponctuelle pour envoyer les retours Strasse.
class GmailSendAuthorization {
  const GmailSendAuthorization({required this.email, required this.accessToken});
  final String email;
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
    final authorization = await account.authorizationClient.authorizeScopes(const ['email', 'profile', 'https://www.googleapis.com/auth/drive.appdata']);
    final accessToken = authorization.accessToken.trim();
    if (accessToken.isEmpty) throw Exception('Google n’a pas fourni de jeton d’accès pour valider la connexion auprès de Supabase.');
    await secure.saveGoogleAccount(email: account.email, id: account.id);
    return GoogleAccountConnectionResult(email: account.email, idToken: idToken, accessToken: accessToken);
  }

  /// Obtient un jeton temporaire pour lire et écrire le dossier privé de Strasse dans Drive.
  Future<DriveSyncAuthorization> authorizeDriveSync() async {
    await _initialize();
    final pendingAuthentication = GoogleSignIn.instance.attemptLightweightAuthentication();
    final account = pendingAuthentication == null ? null : await pendingAuthentication;
    if (account == null) {
      throw Exception('Connectez d’abord votre compte Google dans Compte et synchronisation.');
    }
    const scopes = ['https://www.googleapis.com/auth/drive.appdata'];
    final authorization = await account.authorizationClient.authorizationForScopes(scopes) ??
        await account.authorizationClient.authorizeScopes(scopes);
    final token = authorization.accessToken.trim();
    if (token.isEmpty) throw Exception('Google n’a pas fourni l’autorisation Google Drive. Réessayez.');
    return DriveSyncAuthorization(email: account.email, accessToken: token);
  }

  /// Demande uniquement au moment de l'envoi l'autorisation Gmail nécessaire aux retours.
  /// Le jeton est conservé en mémoire par le SDK et n'est jamais enregistré par Strasse.
  Future<GmailSendAuthorization> authorizeGmailSend() async {
    await _initialize();
    final pendingAuthentication = GoogleSignIn.instance.attemptLightweightAuthentication();
    final account = pendingAuthentication == null ? null : await pendingAuthentication;
    if (account == null) {
      throw Exception('Connectez d’abord votre compte Google dans Compte et synchronisation.');
    }
    const scopes = ['https://www.googleapis.com/auth/gmail.send'];
    final authorization = await account.authorizationClient.authorizationForScopes(scopes) ??
        await account.authorizationClient.authorizeScopes(scopes);
    final token = authorization.accessToken.trim();
    if (token.isEmpty) throw Exception('Google n’a pas fourni l’autorisation Gmail. Réessayez.');
    return GmailSendAuthorization(email: account.email, accessToken: token);
  }

  /// Déconnecte Google et efface l'identité Google locale.
  Future<void> disconnect() async {
    await _initialize();
    await GoogleSignIn.instance.disconnect();
    await secure.clearGoogleAccount();
  }
}
