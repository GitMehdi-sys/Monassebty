import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AppUser? _user;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _error;

  AuthProvider(ApiClient client) : _authService = AuthService(client);

  AppUser? get user => _user;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;

  Future<void> init() async {
    _isInitializing = true;
    notifyListeners();
    try {
      _user = await _authService.checkActiveSession();
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> refreshSession() async {
    try {
      _user = await _authService.checkActiveSession();
      notifyListeners();
    } catch (_) {}
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendSignInOtp(String phone) =>
      _runAction(() => _authService.signInSendOtp(phone));

  Future<bool> verifySignInOtp(String phone, String otp) =>
      _runAction(() async {
        _user = await _authService.verifySignInOtp(phone, otp);
      });

  Future<bool> sendSignUpOtp(String fullName, String phone) =>
      _runAction(() => _authService.signUpSendOtp(fullName, phone));

  Future<bool> verifySignUpOtp({
    required String fullName,
    required String phone,
    required String otp,
  }) =>
      _runAction(() async {
        _user = await _authService.verifySignUpOtp(
          fullName: fullName,
          phone: phone,
          otp: otp,
        );
      });

  Future<bool> vendorLogin(String identifier, String password) =>
      _runAction(() async {
        _user = await _authService.vendorLogin(identifier, password);
      });

  Future<bool> registerVendorSendOtp({
    required String phone,
    required String password,
    required Map<String, dynamic> vendorRequest,
    required Uint8List brandIconBytes,
    required String brandIconName,
    required String brandIconMimeType,
  }) =>
      _runAction(() => _authService.registerVendorSendOtp(
            phone: phone,
            password: password,
            vendorRequest: vendorRequest,
            brandIconBytes: brandIconBytes,
            brandIconName: brandIconName,
            brandIconMimeType: brandIconMimeType,
          ));

  Future<bool> verifyVendorOtp({
    required String phone,
    required String otp,
    required String password,
    required Map<String, dynamic> vendorRequest,
  }) =>
      _runAction(() => _authService.verifyVendorOtp(
            phone: phone,
            otp: otp,
            password: password,
            vendorRequest: vendorRequest,
          ));

  Future<bool> requestVendorResetOtp(String phone) =>
      _runAction(() => _authService.requestVendorResetOtp(phone));

  Future<bool> verifyVendorResetOtp(String phone, String otp) =>
      _runAction(() => _authService.verifyVendorResetOtp(phone, otp));

  Future<bool> resetVendorPassword(String newPassword) =>
      _runAction(() => _authService.resetVendorPassword(newPassword));

  Future<bool> adminLogin(String identifier, String password) =>
      _runAction(() async {
        _user = await _authService.adminLogin(identifier, password);
      });

  Future<bool> requestAdminResetOtp(String phone) =>
      _runAction(() => _authService.requestAdminResetOtp(phone));

  Future<bool> verifyAdminResetOtp(String phone, String otp) =>
      _runAction(() => _authService.verifyAdminResetOtp(phone, otp));

  Future<bool> resetAdminPassword(String newPassword) =>
      _runAction(() => _authService.resetAdminPassword(newPassword));

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } finally {
      _user = null;
      _error = null;
      _isLoading = false;
      notifyListeners();
    }
  }
}
