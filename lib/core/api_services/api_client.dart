import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';

class ApiClient {
  ApiClient._();

  static Dio? _dio;
  static VoidCallback? _onSessionExpired;

  static Dio get dio {
    _ensureInitialized();
    return _dio!;
  }

  static Future<void> init({required VoidCallback onSessionExpired}) async {
    _onSessionExpired = onSessionExpired;
    _ensureInitialized();
  }

  static void _ensureInitialized() {
    if (_dio != null) return;

    final String base = ApiEndpoint.BASEURL.endsWith('/')
        ? ApiEndpoint.BASEURL.substring(0, ApiEndpoint.BASEURL.length - 1)
        : ApiEndpoint.BASEURL;

    final instance = Dio(
      BaseOptions(
        baseUrl: base,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    instance.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final bool isRefreshEndpoint = options.path.contains('/auth/refresh');
          if (isRefreshEndpoint) {
            final String? cookie = await SaveDataLocal.getRefreshCookie();
            if (cookie != null && cookie.isNotEmpty) {
              options.headers['Cookie'] = 'refreshToken=$cookie';
            }
            options.headers.remove('Authorization');
          } else {
            final String? token = await SaveDataLocal.getToken();
            if (token != null &&
                token.isNotEmpty &&
                !options.headers.containsKey('Authorization')) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          await _captureRefreshCookie(response.headers['set-cookie']);
          handler.next(response);
        },
        onError: (DioException err, handler) async {
          final int? statusCode = err.response?.statusCode;
          final String path = err.requestOptions.path;

          final bool isAuthEndpoint =
              path.contains('/auth/login') ||
              path.contains('/auth/verify-otp') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');

          if (statusCode == 401 &&
              !isAuthEndpoint &&
              err.requestOptions.extra['_retried'] != true) {
            final String? newAccessToken = await refreshAccessToken();

            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              final retryOptions = err.requestOptions;
              retryOptions.extra['_retried'] = true;
              retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

              try {
                final response = await instance.fetch(retryOptions);
                return handler.resolve(response);
              } catch (retryErr) {
                if (retryErr is DioException) {
                  return handler.reject(retryErr);
                }
              }
            } else {
              await handleSessionExpired();
              return handler.reject(err);
            }
          }

          handler.next(err);
        },
      ),
    );

    _dio = instance;
  }

  static Future<void> _captureRefreshCookie(List<String>? setCookies) async {
    if (setCookies == null || setCookies.isEmpty) return;
    for (final raw in setCookies) {
      final match = RegExp(r'refreshToken=([^;]+)').firstMatch(raw);
      if (match != null) {
        final String cookieVal = (match.group(1) ?? '').trim();
        if (cookieVal.isNotEmpty) {
          await SaveDataLocal.saveRefreshCookie(cookieVal);
          log('REFRESH COOKIE SAVED');
        }
      }
    }
  }

  /// Refreshes the 24h accessToken using the 90-day HttpOnly refreshToken cookie.
  static Future<String?> refreshAccessToken() async {
    try {
      final String? refreshCookie = await SaveDataLocal.getRefreshCookie();
      if (refreshCookie == null || refreshCookie.isEmpty) {
        return null;
      }

      final refreshDio = Dio(
        BaseOptions(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Cookie': 'refreshToken=$refreshCookie',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      final response = await refreshDio.post(ApiEndpoint.refreshToken);
      log('REFRESH TOKEN STATUS: ${response.statusCode}');
      log('REFRESH TOKEN RESPONSE: ${response.data}');

      if (response.statusCode == 200 && response.data is Map) {
        await _captureRefreshCookie(response.headers['set-cookie']);
        final Map<String, dynamic> data = Map<String, dynamic>.from(
          response.data as Map,
        );
        final dynamic newToken = data['data'] is Map
            ? data['data']['accessToken']
            : null;
        if (newToken != null && newToken.toString().trim().isNotEmpty) {
          final String cleanToken = newToken.toString().trim();
          await SaveDataLocal.saveAccessToken(cleanToken);
          return cleanToken;
        }
      }
      return null;
    } catch (e) {
      log('REFRESH TOKEN ERROR: $e');
      return null;
    }
  }

  static Future<void> clearCookies() async {
    await SaveDataLocal.clearRefreshCookie();
  }

  static Future<void> handleSessionExpired() async {
    await SaveDataLocal.clearUserData();
    await clearCookies();
    if (_onSessionExpired != null) {
      _onSessionExpired!.call();
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }
}
