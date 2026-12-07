import 'dart:convert';
import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SaveDataLocal {
  SaveDataLocal._();

  static const String userData = 'UserData';
  static const String userToken = 'UserToken';
  static const String userId = 'UserId';
  static const String userName = 'UserName';
  static const String userEmail = 'UserEmail';
  static const String userRole = 'UserRole';
  static const String companyId = 'CompanyId';
  static const String isLoggedInKey = 'IsLoggedIn';
  static const String refreshCookieKey = 'RefreshCookie';

  static String? cachedRole;

  static bool get isTechnicianCached =>
      (cachedRole ?? '').trim().toLowerCase() == 'technician';

  static bool get isClientCached =>
      (cachedRole ?? '').trim().toLowerCase() == 'client';

  static Future<bool> isTechnician() async {
    final role = await getRole();
    return (role ?? '').trim().toLowerCase() == 'technician';
  }

  static Future<bool> isClient() async {
    final role = await getRole();
    return (role ?? '').trim().toLowerCase() == 'client';
  }

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: true,
    ),
  );

  static Future<void> saveLoginData(
    Map<String, dynamic> response, {
    required String email,
  }) async {
    try {
      final data = Map<String, dynamic>.from(response['data'] ?? {});
      final user = Map<String, dynamic>.from(data['user'] ?? {});
      final token = data['accessToken']?.toString() ?? '';
      final role = (user['role']?.toString() ?? '').trim().isNotEmpty
          ? user['role'].toString().trim()
          : 'CompanyAdmin';
      if (token.isEmpty) {
        throw Exception('Token is missing.');
      }
      cachedRole = role;
      final String userJson = jsonEncode(response);

      await Future.wait([
        _secureStorage.write(key: userData, value: userJson),
        _secureStorage.write(key: userToken, value: token),
        _secureStorage.write(key: userId, value: user['id']?.toString() ?? ''),
        _secureStorage.write(
          key: userName,
          value: user['name']?.toString() ?? '',
        ),
        _secureStorage.write(
          key: userEmail,
          value: user['email']?.toString() ?? email,
        ),
        _secureStorage.write(key: userRole, value: role),
        _secureStorage.write(
          key: companyId,
          value: user['companyId']?.toString() ?? '',
        ),
        _secureStorage.write(key: isLoggedInKey, value: 'true'),
      ]);

      log('LOGIN DATA SAVED SUCCESSFULLY');
    } catch (e) {
      log('SAVE LOGIN DATA ERROR: $e');
      rethrow;
    }
  }

  // GET COMPLETE LOGIN DATA
  static Future<Map<String, dynamic>?> getDataFromLocal() async {
    try {
      final String? data = await _secureStorage.read(key: userData);
      if (data == null || data.isEmpty) {
        return null;
      }
      return Map<String, dynamic>.from(jsonDecode(data));
    } catch (e) {
      log('GET LOGIN DATA ERROR: $e');
      return null;
    }
  }

  // SAVE / UPDATE ACCESS TOKEN
  static Future<void> saveAccessToken(String token) async {
    try {
      await _secureStorage.write(key: userToken, value: token);
    } catch (e) {
      log('SAVE ACCESS TOKEN ERROR: $e');
    }
  }

  // SAVE / GET / CLEAR REFRESH COOKIE
  static Future<void> saveRefreshCookie(String cookieValue) async {
    try {
      await _secureStorage.write(key: refreshCookieKey, value: cookieValue);
    } catch (e) {
      log('SAVE REFRESH COOKIE ERROR: $e');
    }
  }

  static Future<String?> getRefreshCookie() async {
    try {
      final cookie = await _secureStorage.read(key: refreshCookieKey);
      if (cookie == null || cookie.isEmpty || cookie == 'null') {
        return null;
      }
      return cookie;
    } catch (e) {
      log('GET REFRESH COOKIE ERROR: $e');
      return null;
    }
  }

  static Future<void> clearRefreshCookie() async {
    try {
      await _secureStorage.delete(key: refreshCookieKey);
    } catch (e) {
      log('CLEAR REFRESH COOKIE ERROR: $e');
    }
  }

  // GET TOKEN
  static Future<String?> getToken() async {
    try {
      final token = await _secureStorage.read(key: userToken);
      if (token == null || token.isEmpty || token == 'null') {
        return null;
      }
      return token;
    } catch (e) {
      log('GET TOKEN ERROR: $e');
      return null;
    }
  }

  // GET USER ROLE
  static Future<String?> getRole() async {
    final role = await _secureStorage.read(key: userRole);
    cachedRole = role;
    return role;
  }
  // GET USER ID
  static Future<String?> getUserId() async {
    return _secureStorage.read(key: userId);
  }
  // GET USER NAME
  static Future<String?> getUserName() async {
    return _secureStorage.read(key: userName);
  }
  // GET EMAIL
  static Future<String?> getEmail() async {
    return _secureStorage.read(key: userEmail);
  }
  // GET COMPANY ID
  static Future<String?> getCompanyId() async {
    return _secureStorage.read(key: companyId);
  }
  // GET TOKEN SESSION
  static Future<bool> hasLoginSession() async {
    try {
      final token = await getToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // JWT TOKEN EXPIRY CHECK
  static Future<bool> isTokenValid() async {
    try {
      final token = await getToken();
      if (token == null) return false;
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      if (payload is! Map) return false;
      final exp = payload['exp'];
      if (exp is! num) return false;
      final expiryTime = exp.toInt();
      final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return expiryTime > currentTime;
    } catch (e) {
      log('TOKEN VALIDATION ERROR: $e');
      return false;
    }
  }

  // GET VALID TOKEN
  static Future<String> getValidToken() async {
    final token = await getToken();
    final isValid = await isTokenValid();
    if (token == null || !isValid) {
      throw Exception('Session expired. Please login again.');
    }
    return token;
  }

  // CLEAR ALL LOGIN DATA
  static Future<void> clearUserData() async {
    try {
      await _secureStorage.deleteAll();
      cachedRole = null;
      log('ALL SECURE LOGIN DATA CLEARED');
    } catch (e) {
      log('CLEAR STORAGE ERROR: $e');
      rethrow;
    }
  }
}
