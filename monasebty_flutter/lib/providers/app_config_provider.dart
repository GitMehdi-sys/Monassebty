import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api/api_client.dart';
import '../services/public_service.dart';

enum BackendConnectionState { checking, connected, offline }

class AppConfigProvider extends ChangeNotifier {
  static const String _baseUrlKey = 'monasebty_backend_url';
  static const String _originKey = 'monasebty_trusted_origin';
  static const String _fallbackKey = 'monasebty_allow_beta_fallback';

  final ApiClient apiClient;
  late final PublicService publicService;

  String _baseUrl = ApiClient.defaultBaseUrl;
  String _trustedOrigin = ApiClient.defaultTrustedOrigin;
  bool _allowBetaFallback = true;
  BackendConnectionState _connectionState = BackendConnectionState.checking;
  String? _lastConnectionError;

  AppConfigProvider(this.apiClient) {
    publicService = PublicService(apiClient);
  }

  String get baseUrl => _baseUrl;
  String get trustedOrigin => _trustedOrigin;
  bool get allowBetaFallback => _allowBetaFallback;
  BackendConnectionState get connectionState => _connectionState;
  String? get lastConnectionError => _lastConnectionError;
  bool get isConnected => _connectionState == BackendConnectionState.connected;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_baseUrlKey) ?? ApiClient.defaultBaseUrl;
    _trustedOrigin = prefs.getString(_originKey) ?? ApiClient.defaultTrustedOrigin;
    _allowBetaFallback = prefs.getBool(_fallbackKey) ?? true;

    await apiClient.init(baseUrl: _baseUrl, trustedOrigin: _trustedOrigin);
    await testConnection();
  }

  Future<bool> testConnection() async {
    _connectionState = BackendConnectionState.checking;
    _lastConnectionError = null;
    notifyListeners();

    try {
      await publicService.getFilters();
      _connectionState = BackendConnectionState.connected;
      _lastConnectionError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _connectionState = BackendConnectionState.offline;
      _lastConnectionError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateServerSettings({
    required String baseUrl,
    required String trustedOrigin,
    required bool allowBetaFallback,
  }) async {
    _baseUrl = baseUrl.trim().isEmpty ? ApiClient.defaultBaseUrl : baseUrl.trim();
    _trustedOrigin = trustedOrigin.trim().isEmpty
        ? ApiClient.defaultTrustedOrigin
        : trustedOrigin.trim();
    _allowBetaFallback = allowBetaFallback;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, _baseUrl);
    await prefs.setString(_originKey, _trustedOrigin);
    await prefs.setBool(_fallbackKey, _allowBetaFallback);

    await apiClient.updateConfig(
      baseUrl: _baseUrl,
      trustedOrigin: _trustedOrigin,
    );
    return testConnection();
  }
}
