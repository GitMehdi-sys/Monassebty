import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../models/dashboard_models.dart';
import '../models/listing_model.dart';

class AdminDashboardService {
  final ApiClient _client;

  AdminDashboardService(this._client);

  Dio get _dio => _client.dio;

  Future<AdminStats> getStats() async {
    try {
      final res = await _dio.get('/dashboard/admin/stats');
      return AdminStats.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<Map<String, dynamic>> data, PaginationMeta pagination})> getList(
    String resource, {
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/dashboard/admin/$resource',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<Map<String, dynamic>> getDetail(String resource, String id) async {
    try {
      final res = await _dio.get('/dashboard/admin/$resource/$id');
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> approveService(String serviceId) async {
    try {
      await _dio.patch('/dashboard/admin/services/$serviceId/approve');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> rejectService(String serviceId) async {
    try {
      await _dio.delete('/dashboard/admin/services/$serviceId/reject');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> revertService(String serviceId) async {
    try {
      await _dio.patch('/dashboard/admin/services/$serviceId/revert');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> approveCard(String cardId) async {
    try {
      await _dio.patch('/dashboard/admin/cards/$cardId/approve');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> rejectCard(String cardId) async {
    try {
      await _dio.delete('/dashboard/admin/cards/$cardId/reject');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> revertCard(String cardId) async {
    try {
      await _dio.patch('/dashboard/admin/cards/$cardId/revert');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _dio.patch('/dashboard/admin/bookings/$bookingId/cancel');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await _dio.patch('/dashboard/admin/reviews/$reviewId/delete');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> toggleUserBlock(String userId) async {
    try {
      await _dio.patch('/dashboard/admin/users/$userId/toggle-block');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> approveVendor(String userId) async {
    try {
      await _dio.post('/admins/approve-vendor', data: {'userId': userId});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> rejectVendor(String userId) async {
    try {
      await _dio.post('/admins/reject-vendor', data: {'userId': userId});
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
