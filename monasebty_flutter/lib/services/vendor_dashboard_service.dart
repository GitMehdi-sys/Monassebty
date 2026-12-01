import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../core/api/api_client.dart';
import '../models/dashboard_models.dart';
import '../models/listing_model.dart';

class VendorUploadFile {
  final Uint8List bytes;
  final String filename;
  final String mimeType;

  const VendorUploadFile({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });
}

class VendorDashboardService {
  final ApiClient _client;

  VendorDashboardService(this._client);

  Dio get _dio => _client.dio;

  Future<VendorStats> getStats() async {
    try {
      final res = await _dio.get('/vendor/dashboard/stats');
      return VendorStats.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<Map<String, dynamic>> data, PaginationMeta pagination})> getServices({
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/vendor/dashboard/services',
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

  Future<Map<String, dynamic>> getServiceById(String serviceId) async {
    try {
      final res = await _dio.get('/vendor/dashboard/services/$serviceId');
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> saveService({
    String? serviceId,
    required Map<String, dynamic> fields,
    List<VendorUploadFile> photos = const [],
  }) async {
    try {
      final map = <String, dynamic>{
        'category': fields['category'],
        'name': fields['name'],
        'city': fields['city'],
        'address': fields['address'] ?? '',
        'location_map': fields['location_map'] ?? '',
        'description': fields['description'],
        'additional_info': fields['additional_info'] ?? '',
        'price_range': fields['price_range'],
        'discount': (fields['discount'] ?? 0).toString(),
        'working_hours': fields['working_hours'],
        'working_days': jsonEncode(fields['working_days'] ?? []),
        'pricing_packages': jsonEncode(fields['pricing_packages'] ?? []),
        'details': jsonEncode(fields['details'] ?? {}),
      };

      if (fields['discount_expiry'] != null &&
          fields['discount_expiry'].toString().isNotEmpty) {
        map['discount_expiry'] = fields['discount_expiry'].toString();
      }

      if (photos.isNotEmpty) {
        map['photos'] = photos
            .map((p) => MultipartFile.fromBytes(
                  p.bytes,
                  filename: p.filename,
                  contentType: MediaType.parse(p.mimeType),
                ))
            .toList();
      }

      final formData = FormData.fromMap(map);
      if (serviceId == null) {
        await _dio.post('/vendor/services', data: formData);
      } else {
        await _dio.put('/vendor/services/$serviceId', data: formData);
      }
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> deleteService(String serviceId) async {
    try {
      await _dio.delete('/vendor/dashboard/services/$serviceId');
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<Map<String, dynamic>> data, PaginationMeta pagination})> getCards({
    int page = 1,
    int limit = 5,
  }) async {
    try {
      final res = await _dio.get(
        '/vendor/dashboard/cards',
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

  Future<Map<String, dynamic>> getCardById(String cardId) async {
    try {
      final res = await _dio.get('/vendor/dashboard/cards/$cardId');
      return Map<String, dynamic>.from(res.data as Map);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> saveCard({
    String? cardId,
    required Map<String, dynamic> fields,
    VendorUploadFile? frontImage,
  }) async {
    try {
      final map = <String, dynamic>{
        'type': fields['type'],
        'name': fields['name'],
        'price_per_card': fields['price_per_card'].toString(),
        'quantity_available': fields['quantity_available'].toString(),
        'city': fields['city'],
        'format': jsonEncode(fields['format'] ?? []),
        'design_time': fields['design_time'],
        'description': fields['description'] ?? '',
      };

      if (fields['dimensions'] != null && fields['dimensions'].toString().isNotEmpty) {
        map['dimensions'] = fields['dimensions'].toString();
      }
      if (fields['settings'] != null) {
        map['settings'] = fields['settings'] is String
            ? fields['settings']
            : jsonEncode(fields['settings']);
      }
      if (frontImage != null) {
        map['front_image'] = MultipartFile.fromBytes(
          frontImage.bytes,
          filename: frontImage.filename,
          contentType: MediaType.parse(frontImage.mimeType),
        );
      }

      final formData = FormData.fromMap(map);
      if (cardId == null) {
        await _dio.post('/vendor/cards', data: formData);
      } else {
        await _dio.put('/vendor/cards/$cardId', data: formData);
      }
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<void> deleteCard(String cardId) async {
    try {
      await _dio.delete('/vendor/dashboard/cards/$cardId');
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
        '/vendor/dashboard/bookings',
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

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _dio.patch(
        '/vendor/dashboard/bookings/$bookingId/status',
        data: {'status': status},
      );
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
