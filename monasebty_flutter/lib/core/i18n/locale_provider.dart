import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  static const String storageKey = 'monasebty-language';
  static const List<String> supportedLocales = ['en', 'fr', 'ar'];

  String _locale = 'en';
  final Map<String, Map<String, dynamic>> _dictionaries = {};
  bool _loaded = false;

  String get locale => _locale;
  bool get isRtl => _locale == 'ar';
  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;
  Locale get flutterLocale => Locale(_locale);
  bool get loaded => _loaded;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(storageKey);
    if (saved != null && supportedLocales.contains(saved)) {
      _locale = saved;
    }

    await Future.wait([
      _loadDictionary('fr'),
      _loadDictionary('ar'),
    ]);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _loadDictionary(String code) async {
    try {
      final raw = await rootBundle.loadString('assets/locales/$code.json');
      _dictionaries[code] = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _dictionaries[code] = {};
    }
  }

  Future<void> setLocale(String nextLocale) async {
    if (!supportedLocales.contains(nextLocale) || nextLocale == _locale) return;
    _locale = nextLocale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, nextLocale);
  }

  String t(String key, [Map<String, dynamic>? params]) {
    String template = key;
    if (_locale != 'en') {
      final dict = _dictionaries[_locale];
      final messages = dict?['messages'] as Map<String, dynamic>?;
      final translated = messages?[key];
      if (translated is String && translated.isNotEmpty) {
        template = translated;
      }
    }
    if (params == null || params.isEmpty) return template;
    var output = template;
    params.forEach((k, v) {
      output = output.replaceAll('{$k}', v?.toString() ?? '');
    });
    return output;
  }

  String tVendor(String id, String field, String? fallback) {
    if (_locale != 'en') {
      final dict = _dictionaries[_locale];
      final vendors = dict?['vendors'] as Map<String, dynamic>?;
      final entry = vendors?[id] as Map<String, dynamic>?;
      final val = entry?[field];
      if (val is String && val.isNotEmpty) return val;
    }
    return fallback ?? '';
  }

  String formatNumber(num value) {
    final formatter = intl.NumberFormat.decimalPattern(_locale == 'ar' ? 'ar_MA' : _locale == 'fr' ? 'fr_MA' : 'en_US');
    return formatter.format(value);
  }

  String formatMoney(num value) {
    final formatted = formatNumber(value.round());
    if (_locale == 'ar') return '$formatted د.م.';
    return '$formatted MAD';
  }
}
