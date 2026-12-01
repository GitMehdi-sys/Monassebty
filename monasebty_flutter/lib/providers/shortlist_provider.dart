import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/listing_model.dart';

class ShortlistProvider extends ChangeNotifier {
  static const String storageKey = 'monasebty-laayoune-shortlist-v1';

  List<ListingItem> _items = [];

  List<ListingItem> get items => List.unmodifiable(_items);
  int get count => _items.length;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List;
        _items = decoded
            .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        _items = [];
      }
    }
    notifyListeners();
  }

  bool isSaved(String id) => _items.any((e) => e.id == id);

  Future<void> toggle(ListingItem item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _items.removeAt(idx);
    } else {
      _items.insert(0, item);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(_items.map((e) => e.toJson()).toList()),
    );
  }
}
