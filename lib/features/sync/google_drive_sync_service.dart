import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:strasse/core/storage/preferences_store.dart';
import 'package:strasse/data/repositories/favorites_repository.dart';
import 'package:strasse/data/repositories/trips_repository.dart';
import 'package:strasse/domain/domain.dart';
import 'package:strasse/features/settings/settings_model.dart';
import 'package:strasse/features/sync/google_drive_connection.dart';

/// Sauvegarde les données Strasse dans le dossier privé appDataFolder de Google Drive.
class GoogleDriveSyncService {
  GoogleDriveSyncService({
    required this.connection,
    required this.favorites,
    required this.trips,
    required this.prefs,
    required this.readSettings,
    required this.applySettings,
    Dio? dio,
  }) : _dio = dio ?? Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          validateStatus: (_) => true,
        ));

  static const _fileName = 'strasse-sync-v1.json';
  final GoogleAccountConnection connection;
  final FavoritesRepository favorites;
  final TripsRepository trips;
  final PreferencesStore prefs;
  final AppSettings Function() readSettings;
  final Future<void> Function(Map<String, dynamic>) applySettings;
  final Dio _dio;

  Future<String> _token() async => (await connection.authorizeDriveSync()).accessToken;

  Options _auth(String token, {String? contentType, ResponseType? responseType}) => Options(
        contentType: contentType,
        responseType: responseType,
        headers: {'Authorization': 'Bearer $token'},
      );

  Exception _error(Response<Object?> response, String fallback) {
    final data = response.data;
    final message = data is Map && data['error'] is Map
        ? (data['error'] as Map)['message']?.toString()
        : null;
    return Exception(message?.isNotEmpty == true
        ? message
        : '$fallback (HTTP ${response.statusCode ?? 0}).');
  }

  Future<Map<String, dynamic>?> _find(String token) async {
    final response = await _dio.get<Object?>(
      'https://www.googleapis.com/drive/v3/files',
      queryParameters: {
        'spaces': 'appDataFolder',
        'q': "name = '$_fileName' and trashed = false",
        'pageSize': 10,
        'fields': 'files(id,name,modifiedTime)',
      },
      options: _auth(token),
    );
    if (response.statusCode != 200 || response.data is! Map) {
      throw _error(response, 'Impossible de rechercher la sauvegarde Strasse dans Google Drive.');
    }
    final files = (response.data as Map)['files'];
    if (files is! List) return null;
    final entries = files.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    if (entries.isEmpty) return null;
    entries.sort((a, b) {
      final left = DateTime.tryParse(a['modifiedTime']?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final right = DateTime.tryParse(b['modifiedTime']?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return right.compareTo(left);
    });
    return entries.first;
  }

  Future<Map<String, dynamic>?> _download(String token) async {
    final file = await _find(token);
    if (file == null) return null;
    final id = file['id']?.toString() ?? '';
    if (id.isEmpty) throw const FormatException('Le fichier de sauvegarde Drive ne possède pas d’identifiant.');
    final response = await _dio.get<Object?>(
      'https://www.googleapis.com/drive/v3/files/$id',
      queryParameters: {'alt': 'media'},
      options: _auth(token, responseType: ResponseType.plain),
    );
    if (response.statusCode != 200) {
      throw _error(response, 'Impossible de télécharger la sauvegarde Strasse depuis Google Drive.');
    }
    final decoded = jsonDecode(response.data.toString());
    if (decoded is! Map) throw const FormatException('La sauvegarde Google Drive est invalide.');
    final snapshot = Map<String, dynamic>.from(decoded);
    if (snapshot['schemaVersion'] != 1) {
      throw const FormatException('Le format de sauvegarde Google Drive n’est pas pris en charge.');
    }
    return snapshot;
  }

  Future<bool> restore() async {
    final snapshot = await _download(await _token());
    if (snapshot == null) return false;

    final favoriteRows = snapshot['favorites'];
    if (favoriteRows is List) {
      final values = <Favorite>[];
      for (final raw in favoriteRows.whereType<Map>()) {
        try {
          final row = Map<String, dynamic>.from(raw);
          final data = Map<String, dynamic>.from(row['data'] as Map)
            ..['id'] = row['id']
            ..['updatedAt'] = row['updatedAt']
            ..['deleted'] = row['deleted'] == true;
          values.add(Favorite.fromSyncJson(data));
        } catch (_) {}
      }
      await favorites.applyRemoteFavorites(values);
    }

    final collectionRows = snapshot['collections'];
    if (collectionRows is List) {
      final values = <PlaceCollection>[];
      for (final raw in collectionRows.whereType<Map>()) {
        try {
          final row = Map<String, dynamic>.from(raw);
          final data = Map<String, dynamic>.from(row['data'] as Map)
            ..['id'] = row['id']
            ..['updatedAt'] = row['updatedAt']
            ..['deleted'] = row['deleted'] == true;
          values.add(PlaceCollection.fromSyncJson(data));
        } catch (_) {}
      }
      await favorites.applyRemoteCollections(values);
    }

    final tripRows = snapshot['trips'];
    if (tripRows is List) {
      final values = <PlannedTrip>[];
      for (final raw in tripRows.whereType<Map>()) {
        try {
          final row = Map<String, dynamic>.from(raw);
          final data = Map<String, dynamic>.from(row['data'] as Map)
            ..['id'] = row['id']
            ..['updatedAt'] = row['updatedAt']
            ..['deleted'] = row['deleted'] == true;
          values.add(PlannedTrip.fromSyncJson(data));
        } catch (_) {}
      }
      await trips.applyRemotePlanned(values);
    }

    final remotePreferences = snapshot['preferences'];
    final remoteAtRaw = snapshot['preferencesUpdatedAt'];
    final remoteAt = remoteAtRaw is String ? DateTime.tryParse(remoteAtRaw)?.toUtc() : null;
    final localAt = prefs.settingsUpdatedAt;
    if (remotePreferences is Map && remoteAt != null &&
        (localAt == null || remoteAt.isAfter(localAt))) {
      await applySettings(Map<String, dynamic>.from(remotePreferences));
      await prefs.touchSettings(remoteAt);
    }
    return true;
  }

  Map<String, dynamic> _row(String kind, String id, Map<String, dynamic> json, DateTime updatedAt, bool deleted) {
    final data = Map<String, dynamic>.from(json)
      ..remove('id')
      ..remove('updatedAt')
      ..remove('deleted');
    return {
      'kind': kind,
      'id': id,
      'data': data,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'deleted': deleted,
    };
  }

  Future<void> backup() async {
    final token = await _token();
    final file = await _find(token);
    final favoriteRows = await favorites.allIncludingDeleted();
    final collectionRows = await favorites.allCollectionsIncludingDeleted();
    final tripRows = await trips.allPlannedIncludingDeleted();
    final settingsAt = prefs.settingsUpdatedAt;

    final snapshot = <String, dynamic>{
      'schemaVersion': 1,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'favorites': [
        for (final item in favoriteRows)
          _row('favorite', item.id, item.toSyncJson(), item.updatedAt, item.deleted),
      ],
      'collections': [
        for (final item in collectionRows)
          _row('collection', item.id, item.toSyncJson(), item.updatedAt, item.deleted),
      ],
      'trips': [
        for (final item in tripRows)
          _row('trip', item.id, item.toSyncJson(), item.updatedAt, item.deleted),
      ],
      'preferences': settingsAt == null ? null : readSettings().toSyncJson(),
      'preferencesUpdatedAt': settingsAt?.toUtc().toIso8601String(),
    };

    final id = file?['id']?.toString();
    if (id == null || id.isEmpty) {
      final created = await _dio.post<Object?>(
        'https://www.googleapis.com/drive/v3/files',
        queryParameters: {'fields': 'id'},
        data: {'name': _fileName, 'mimeType': 'application/json', 'parents': ['appDataFolder']},
        options: _auth(token, contentType: Headers.jsonContentType),
      );
      if ((created.statusCode != 200 && created.statusCode != 201) ||
          created.data is! Map || (created.data as Map)['id'] == null) {
        throw _error(created, 'Impossible de créer le fichier de sauvegarde Strasse dans Google Drive.');
      }
      await _upload(token, (created.data as Map)['id'].toString(), snapshot);
    } else {
      await _upload(token, id, snapshot);
    }
  }

  Future<void> _upload(String token, String id, Map<String, dynamic> snapshot) async {
    final response = await _dio.patch<Object?>(
      'https://www.googleapis.com/upload/drive/v3/files/$id',
      queryParameters: {'uploadType': 'media'},
      data: jsonEncode(snapshot),
      options: _auth(token, contentType: 'application/json; charset=utf-8'),
    );
    if (response.statusCode != 200) {
      throw _error(response, 'Impossible de mettre à jour la sauvegarde Strasse dans Google Drive.');
    }
  }
}
