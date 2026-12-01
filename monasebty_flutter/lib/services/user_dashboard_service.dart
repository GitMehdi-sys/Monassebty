import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../models/dashboard_models.dart';
import '../models/listing_model.dart';

class UserDashboardService {
  final ApiClient _client;

  UserDashboardService(this._client);

  Dio get _dio => _client.dio;

  Future<UserStats> getStats() async {
    try {
      final res = await _dio.get('/dashboard/user/stats');
      return UserStats.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<EstimationModel> data, PaginationMeta pagination})> getEstimations({
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/dashboard/user/estimations',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => EstimationModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> addToEstimation({
    List<Map<String, dynamic>> services = const [],
    List<Map<String, dynamic>> cards = const [],
  }) async {
    try {
      await _dio.post('/dashboard/user/estimations', data: {
        'services': services,
        'cards': cards,
      });
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> removeEstimation(String estimationId) async {
    try {
      await _dio.delete('/dashboard/user/estimations/$estimationId');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> removeServiceFromEstimation(String estimationId, String serviceId) async {
    try {
      await _dio.delete('/dashboard/user/estimations/$estimationId/services/$serviceId');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> removeCardFromEstimation(String estimationId, String cardId) async {
    try {
      await _dio.delete('/dashboard/user/estimations/$estimationId/cards/$cardId');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<BookingModel>> convertEstimationToBookings({
    required String estimationId,
    required String dateTime,
  }) async {
    try {
      final res = await _dio.post(
        '/dashboard/user/estimations/$estimationId/convert',
        data: {'estimationId': estimationId, 'date_time': dateTime},
      );
      final list = (res.data['bookings'] as List? ?? [])
          .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return list;
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<BookingModel> data, PaginationMeta pagination})> getBookings({
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/dashboard/user/bookings',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> createBooking({
    String? serviceId,
    String? packageId,
    String? cardTemplateId,
    required String dateTime,
    String? endDate,
    int quantity = 1,
  }) async {
    try {
      final payload = <String, dynamic>{
        'date_time': dateTime,
        'quantity': quantity,
      };
      if (serviceId != null) payload['service_id'] = serviceId;
      if (packageId != null) payload['package_id'] = packageId;
      if (cardTemplateId != null) payload['card_template_id'] = cardTemplateId;
      if (endDate != null) payload['end_date'] = endDate;

      final res = await _dio.post('/dashboard/user/bookings', data: payload);
      return (res.data['message'] ?? 'Booking created successfully').toString();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await _dio.patch('/dashboard/user/bookings/$bookingId/cancel');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<UserReviewEntry> data, PaginationMeta pagination})> getReviews({
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/dashboard/user/reviews',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => UserReviewEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> submitReview({
    required String bookingId,
    required int rating,
    required String comment,
  }) async {
    try {
      await _dio.post('/dashboard/user/reviews', data: {
        'bookingId': bookingId,
        'rating': rating,
        'comment': comment,
      });
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
