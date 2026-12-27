import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/r7_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class DioClient {
  DioClient({String? baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? R7Config.apiBaseUrl,
            // Render free instances may need time to wake from an idle period.
            connectTimeout: const Duration(seconds: R7Config.apiTimeoutSeconds),
            receiveTimeout: const Duration(seconds: R7Config.apiTimeoutSeconds),
            sendTimeout: const Duration(seconds: R7Config.apiTimeoutSeconds),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (R7Config.hasSupabaseConfig) {
            try {
              final token =
                  Supabase.instance.client.auth.currentSession?.accessToken;
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            } catch (_) {
              // Supabase not initialized; skip auth header gracefully.
            }
          }
          handler.next(options);
        },
        onError: (err, handler) {
          if (kDebugMode) {
            debugPrint(
              '[R7 API ERROR] ${err.requestOptions.method} ${err.requestOptions.uri} -> ${err.response?.statusCode}: ${err.message}',
            );
          }
          handler.next(err);
        },
      ),
    );
  }

  final Dio dio;

  String extractErrorMessage(Object error, {String fallback = 'تعذر الاتصال بالخادم حالياً.'}) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['error'] is String) {
        return data['error'] as String;
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'انتهت مهلة الاتصال بالخادم. يرجى المحاولة مجدداً.';
      }
      if (error.type == DioExceptionType.connectionError) {
        return 'لا يوجد اتصال بالخادم حالياً. تأكد من تشغيل الخادم واتصال الشبكة.';
      }
    }
    if (error is ApiException) return error.message;
    return fallback;
  }
}

final dioClientProvider = Provider<DioClient>((ref) => DioClient());
