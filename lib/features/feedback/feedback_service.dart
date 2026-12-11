import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:strasse/core/core.dart';

/// Enregistre les retours dans Supabase ; le Worker Strasse reste le secours si PostgREST est indisponible.
class FeedbackService {
  FeedbackService({
    Dio? dio,
    this.baseUrl = AppConfig.strasseServerUrl,
    String userAgent = '',
    String supabaseUrl = AppConfig.defaultSupabaseUrl,
    String supabaseKey = AppConfig.defaultSupabasePublishableKey,
  })  : supabaseUrl = (supabaseUrl.trim().isEmpty ? AppConfig.defaultSupabaseUrl : supabaseUrl.trim()).replaceAll(RegExp(r'/+$'), ''),
        supabaseKey = supabaseKey.trim().isEmpty ? AppConfig.defaultSupabasePublishableKey : supabaseKey.trim(),
        _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              sendTimeout: const Duration(seconds: 20),
              headers: {'Accept': 'application/json', if (userAgent.isNotEmpty) 'User-Agent': userAgent},
              validateStatus: (_) => true,
            ));

  final Dio _dio;
  final String baseUrl;
  final String supabaseUrl;
  final String supabaseKey;

  static const int minLength = 10;
  static const int maxLength = 4000;

  static bool responseAccepted(int? status, Object? data) =>
      status != null && status >= 200 && status < 300 && data is Map && data['success'] == true;

  static String subject(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'Feedback ' + two(now.day) + '/' + two(now.month) + '/' + now.year.toString();
  }

  static String? validate(String text) {
    final value = text.trim();
    if (value.length < minLength) return 'Écrivez au moins ' + minLength.toString() + ' caractères.';
    if (value.length > maxLength) return 'Le message est trop long (maximum ' + maxLength.toString() + ' caractères).';
    return null;
  }

  static String technicalInfo() => 'Strasse ' + AppConfig.version + ' · ' + defaultTargetPlatform.name;

  static String body(String text, {String? technical}) =>
      technical == null ? text.trim() : text.trim() + '\n\n---\n' + technical;

  Future<void> send(String text, {String? technical, String? replyTo}) async {
    final problem = validate(text);
    if (problem != null) throw Failure(FailureKind.client, problem, code: 'invalid_feedback');

    final trimmedReply = replyTo?.trim() ?? '';
    final message = body(text, technical: technical);
    final endpoint = baseUrl.replaceFirst(RegExp(r'/+$'), '') + '/v1/feedback';
    Object? emailFailure;

    // Le Worker est prioritaire : il confirme uniquement si le fournisseur e-mail accepte le message.
    try {
      final response = await _dio.post<Object?>(
        endpoint,
        data: {'message': message, if (trimmedReply.isNotEmpty) 'replyTo': trimmedReply},
        options: Options(contentType: Headers.jsonContentType),
      );
      if (responseAccepted(response.statusCode, response.data)) return;
      final data = response.data;
      final reason = data is Map
          ? data['error'] is Map
              ? (data['error'] as Map)['message']?.toString()
              : data['message']?.toString()
          : null;
      emailFailure = Failure(
        FailureKind.server,
        reason?.isNotEmpty == true ? reason! : 'Le serveur de retours a refusé l’envoi (HTTP ${response.statusCode ?? 0}).',
        code: data is Map && data['error'] is Map ? (data['error'] as Map)['code']?.toString() : 'feedback_rejected',
      );
    } on DioException catch (error) {
      emailFailure = Failure.fromDio(error);
    } catch (error) {
      emailFailure = error;
    }

    // Secours : conserver le message en base, sans jamais annoncer qu'un e-mail a été envoyé.
    try {
      final response = await _dio.post<Object?>(
        '$supabaseUrl/rest/v1/feedback',
        data: {
          'message': message,
          if (trimmedReply.isNotEmpty) 'reply_to': trimmedReply,
          'app_version': AppConfig.version,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        },
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {'apikey': supabaseKey, 'Prefer': 'return=minimal'},
        ),
      );
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        throw Failure(
          FailureKind.server,
          'Votre retour a été conservé, mais l’e-mail n’a pas pu être envoyé. ${toFailure(emailFailure).message}',
          code: 'feedback_saved_email_failed',
        );
      }
      final data = response.data;
      final reason = data is Map ? (data['message'] ?? data['msg'] ?? data['error'])?.toString() : null;
      throw Failure(
        FailureKind.server,
        'L’envoi de l’e-mail a échoué (${toFailure(emailFailure).message}) et le retour n’a pas pu être conservé dans Supabase${reason?.isNotEmpty == true ? ' : $reason' : '.'}',
        code: 'feedback_unavailable',
      );
    } on DioException catch (error) {
      throw Failure(
        FailureKind.server,
        'L’e-mail n’a pas été envoyé (${toFailure(emailFailure).message}) et le retour n’a pas pu être conservé : ${Failure.fromDio(error).message}',
        code: 'feedback_unavailable',
      );
    }
  }
}
