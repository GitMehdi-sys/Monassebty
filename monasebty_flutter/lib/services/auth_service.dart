import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../core/api/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _client;

  AuthService(this._client);

  Dio get _dio => _client.dio;

  Future<AppUser?> checkActiveSession() async {
    for (final endpoint in [
      '/vendor/check-auth',
      '/users/check-auth',
      '/admins/check-auth',
    ]) {
      try {
        final res = await _dio.get(endpoint);
        final data = res.data;
        if (data is Map && data['user'] is Map) {
          return AppUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
        }
      } catch (_) {
        // Continue checking the next role endpoint.
      }
    }
    return null;
  }

  // --- Couple / User OTP Auth ---
  Future<void> signInSendOtp(String phone) async {
    try {
      await _dio.post('/users/sign-in', data: {'phone': phone});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<AppUser> verifySignInOtp(String phone, String otp) async {
    try {
      final res = await _dio.post('/users/verify-sign-in-otp', data: {
        'phone': phone,
        'otp': otp,
      });
      return AppUser.fromJson(Map<String, dynamic>.from(res.data['user'] as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> signUpSendOtp(String fullName, String phone) async {
    try {
      await _dio.post('/users/sign-up', data: {
        'full_name': fullName,
        'phone': phone,
      });
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<AppUser> verifySignUpOtp({
    required String fullName,
    required String phone,
    required String otp,
  }) async {
    try {
      final res = await _dio.post('/users/verify-sign-up-otp', data: {
        'full_name': fullName,
        'phone': phone,
        'otp': otp,
      });
      return AppUser.fromJson(Map<String, dynamic>.from(res.data['user'] as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  // --- Vendor Auth & Onboarding ---
  Future<AppUser> vendorLogin(String identifier, String password) async {
    try {
      final res = await _dio.post('/vendor/login', data: {
        'identifier': identifier,
        'password': password,
      });
      final userJson = (res.data['vendor'] ?? res.data['user']) as Map;
      return AppUser.fromJson(Map<String, dynamic>.from(userJson));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> registerVendorSendOtp({
    required String phone,
    required String password,
    required Map<String, dynamic> vendorRequest,
    required Uint8List brandIconBytes,
    required String brandIconName,
    required String brandIconMimeType,
  }) async {
    try {
      final formMap = <String, dynamic>{
        'phone': phone,
        'password': password,
        'brand_icon': MultipartFile.fromBytes(
          brandIconBytes,
          filename: brandIconName,
          contentType: MediaType.parse(brandIconMimeType),
        ),
      };
      vendorRequest.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          formMap['vendorRequest[$key]'] = value.toString();
        }
      });

      final formData = FormData.fromMap(formMap);
      await _dio.post('/users/register-vendor', data: formData);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> verifyVendorOtp({
    required String phone,
    required String otp,
    required String password,
    required Map<String, dynamic> vendorRequest,
  }) async {
    try {
      await _dio.post('/users/verify-vendor-otp', data: {
        'phone': phone,
        'otp': otp,
        'password': password,
        'vendorRequest': vendorRequest,
      });
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> requestVendorResetOtp(String phone) async {
    try {
      await _dio.post('/vendor/request-otp', data: {'phone': phone});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> verifyVendorResetOtp(String phone, String otp) async {
    try {
      await _dio.post('/vendor/verify-otp', data: {'phone': phone, 'otp': otp});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> resetVendorPassword(String newPassword) async {
    try {
      await _dio.patch('/vendor/reset-password', data: {'newPassword': newPassword});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  // --- Admin Auth ---
  Future<AppUser> adminLogin(String identifier, String password) async {
    try {
      final res = await _dio.post('/admins/login', data: {
        'identifier': identifier,
        'password': password,
      });
      return AppUser.fromJson(Map<String, dynamic>.from(res.data['admin'] as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> requestAdminResetOtp(String phone) async {
    try {
      await _dio.post('/admins/request-otp', data: {'phone': phone});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> verifyAdminResetOtp(String phone, String otp) async {
    try {
      await _dio.post('/admins/verify-otp', data: {'phone': phone, 'otp': otp});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> resetAdminPassword(String newPassword) async {
    try {
      await _dio.patch('/admins/reset-password', data: {'newPassword': newPassword});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      try {
        await _dio.post('/users/logout');
      } catch (_) {}
    }
  }
}
