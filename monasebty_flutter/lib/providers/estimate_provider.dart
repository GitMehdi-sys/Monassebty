import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../models/dashboard_models.dart';
import '../services/user_dashboard_service.dart';

class EstimateEntry {
  final String type; // 'service' or 'card'
  final String itemId;
  final String? packageId;
  final String name;
  final String? subtitle;
  final int quantity;
  final num unitPrice;

  const EstimateEntry({
    required this.type,
    required this.itemId,
    this.packageId,
    required this.name,
    this.subtitle,
    required this.quantity,
    required this.unitPrice,
  });

  num get subtotal => unitPrice * quantity;
}

class EstimateProvider extends ChangeNotifier {
  final UserDashboardService _service;

  String? _activeEstimationId;
  List<EstimateEntry> _items = [];
  num _totalCost = 0;
  bool _loading = false;
  String? _error;

  EstimateProvider(ApiClient client) : _service = UserDashboardService(client);

  String? get activeEstimationId => _activeEstimationId;
  List<EstimateEntry> get items => _items;
  num get totalCost => _totalCost;
  bool get loading => _loading;
  String? get error => _error;
  int get itemCount => _items.length;

  Future<void> fetchEstimation() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _service.getEstimations(page: 1, limit: 5);
      final active = result.data.where((e) => e.status == 'active').toList();
      final target = active.isNotEmpty ? active.first : (result.data.isNotEmpty ? result.data.first : null);
      if (target == null) {
        _activeEstimationId = null;
        _items = [];
        _totalCost = 0;
      } else {
        _activeEstimationId = target.estimationId;
        _items = [
          ...target.services.map((s) => EstimateEntry(
                type: 'service',
                itemId: s.serviceId,
                packageId: s.packageId,
                name: s.name,
                subtitle: s.packageName,
                quantity: s.quantity,
                unitPrice: s.packagePrice,
              )),
          ...target.cards.map((c) => EstimateEntry(
                type: 'card',
                itemId: c.cardId,
                name: c.name,
                quantity: c.quantity,
                unitPrice: c.pricePerCard,
              )),
        ];
        _totalCost = target.totalCost;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void resetLocal() {
    _activeEstimationId = null;
    _items = [];
    _totalCost = 0;
    _error = null;
    notifyListeners();
  }

  Future<bool> addService({
    required String serviceId,
    required String packageId,
    int quantity = 1,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.addToEstimation(services: [
        {
          'serviceId': serviceId,
          'packageId': packageId,
          'quantity': quantity,
        }
      ]);
      await fetchEstimation();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addCard({
    required String cardId,
    int quantity = 1,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.addToEstimation(cards: [
        {
          'cardId': cardId,
          'quantity': quantity,
        }
      ]);
      await fetchEstimation();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeItem(EstimateEntry entry) async {
    if (_activeEstimationId == null) return false;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      if (entry.type == 'service') {
        await _service.removeServiceFromEstimation(_activeEstimationId!, entry.itemId);
      } else {
        await _service.removeCardFromEstimation(_activeEstimationId!, entry.itemId);
      }
      await fetchEstimation();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearEstimate() async {
    if (_activeEstimationId == null) return true;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.removeEstimation(_activeEstimationId!);
      _activeEstimationId = null;
      _items = [];
      _totalCost = 0;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<BookingModel>?> convertToBookings(String dateTimeIso) async {
    if (_activeEstimationId == null) return null;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final bookings = await _service.convertEstimationToBookings(
        estimationId: _activeEstimationId!,
        dateTime: dateTimeIso,
      );
      await fetchEstimation();
      return bookings;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
