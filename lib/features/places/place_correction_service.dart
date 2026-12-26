import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:strasse/core/core.dart';
import 'package:strasse/core/storage/secure_store.dart';
import 'package:strasse/domain/domain.dart';
import 'package:uuid/uuid.dart';

class PlaceCorrectionService {
  PlaceCorrectionService({required String url, required String anonKey, required this.secure})
      : _baseUrl = url.replaceAll(RegExp(r'/+$'), ''),
        _anonKey = anonKey {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'apikey': _anonKey, 'Accept': 'application/json'},
      validateStatus: (status) => status != null && status >= 200 && status < 300,
    ));
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      final token = secure.accessToken;
      final authCall = options.path.startsWith('/auth/v1/token');
      if (!authCall && token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      } else {
        options.headers.remove('Authorization');
      }
      handler.next(options);
    }));
  }

  final String _baseUrl;
  final String _anonKey;
  final SecureStore secure;
  late final Dio _dio;

  String? _userId() {
    final token = secure.accessToken;
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      return payload is Map ? payload['sub'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  bool get isReviewer {
    final token = secure.accessToken;
    if (token == null) return false;
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))));
      final metadata = payload is Map ? payload['app_metadata'] : null;
      return metadata is Map && metadata['strasse_place_reviewer'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _ensureSession() async {
    final refresh = secure.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      throw const Failure(FailureKind.unauthorized, 'Connectez-vous pour continuer.', code: 'sign_in_required');
    }
    final token = secure.accessToken;
    if (token != null) {
      try {
        final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))));
        final expiry = payload is Map ? payload['exp'] : null;
        if (expiry is num && expiry > DateTime.now().millisecondsSinceEpoch / 1000 + 60) return;
      } catch (_) {}
    }
    final response = await _dio.post(
      '/auth/v1/token',
      queryParameters: {'grant_type': 'refresh_token'},
      data: {'refresh_token': refresh},
    );
    final session = response.data as Map;
    await secure.saveSession(
      access: session['access_token'] as String,
      refresh: session['refresh_token'] as String,
      email: (session['user'] as Map?)?['email'] as String?,
    );
  }

  Future<void> submit({
    required Place place,
    required GeoPoint proposedPoint,
    required Uint8List evidence,
    required String filename,
    required String note,
  }) async {
    await _ensureSession();
    final uid = _userId();
    if (uid == null) {
      throw const Failure(FailureKind.unauthorized, 'Session Strasse invalide. Reconnectez-vous.', code: 'invalid_session');
    }
    if (evidence.isEmpty || evidence.length > 10 * 1024 * 1024) {
      throw const Failure(FailureKind.client, 'La photo doit peser moins de 10 Mo.', code: 'invalid_evidence');
    }
    if (note.trim().length < 10) {
      throw const Failure(FailureKind.client, 'Ajoutez une explication d’au moins 10 caractères.', code: 'evidence_note_required');
    }
    final ext = filename.toLowerCase().split('.').last;
    final mime = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw const Failure(FailureKind.client, 'Format accepté : JPG, PNG ou WEBP.', code: 'invalid_evidence_type'),
    };
    final path = '$uid/${const Uuid().v4()}.$ext';
    await _dio.post(
      '/storage/v1/object/strasse-place-evidence/${Uri.encodeComponent(path).replaceAll('%2F', '/')}',
      data: evidence,
      options: Options(
        contentType: mime,
        headers: {'x-upsert': 'false'},
        responseType: ResponseType.json,
      ),
    );
    await _dio.post('/rest/v1/rpc/submit_place_correction', data: {
      'p_source_place_id': place.id,
      'p_place_name': place.title,
      'p_original_lat': place.point.lat,
      'p_original_lon': place.point.lon,
      'p_proposed_lat': proposedPoint.lat,
      'p_proposed_lon': proposedPoint.lon,
      'p_evidence_path': path,
      'p_evidence_note': note.trim(),
    });
  }

  Future<GeoPoint?> correctedPoint(String sourcePlaceId) async {
    final response = await _dio.get('/rest/v1/place_corrections', queryParameters: {
      'select': 'corrected_lat,corrected_lon',
      'source_place_id': 'eq.$sourcePlaceId',
      'limit': 1,
    });
    final rows = response.data;
    if (rows is! List || rows.isEmpty || rows.first is! Map) return null;
    final row = rows.first as Map;
    final lat = row['corrected_lat'];
    final lon = row['corrected_lon'];
    if (lat is! num || lon is! num) return null;
    return GeoPoint(lat.toDouble(), lon.toDouble());
  }

  Future<List<Map<String, dynamic>>> pending() async {
    await _ensureSession();
    if (!isReviewer) throw const Failure(FailureKind.unauthorized, 'Accès réservé à la modération Strasse.');
    final response = await _dio.post('/rest/v1/rpc/list_pending_place_corrections', data: const {});
    if (response.data is! List) return const [];
    return (response.data as List).whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<String> evidenceUrl(String path) async {
    await _ensureSession();
    if (!isReviewer) throw const Failure(FailureKind.unauthorized, 'Accès réservé à la modération Strasse.');
    final response = await _dio.post(
      '/storage/v1/object/sign/strasse-place-evidence/${Uri.encodeComponent(path).replaceAll('%2F', '/')}',
      data: {'expiresIn': 300},
    );
    final signed = response.data is Map ? (response.data as Map)['signedURL']?.toString() : null;
    if (signed == null || signed.isEmpty) throw const Failure(FailureKind.server, 'Impossible de charger le justificatif.');
    return signed.startsWith('http') ? signed : '$_baseUrl$signed';
  }

  Future<void> review(String id, {required bool approve, String? note}) async {
    await _ensureSession();
    if (!isReviewer) throw const Failure(FailureKind.unauthorized, 'Accès réservé à la modération Strasse.');
    await _dio.post('/rest/v1/rpc/review_place_correction', data: {
      'p_id': id,
      'p_approve': approve,
      'p_review_note': note,
    });
  }
}
