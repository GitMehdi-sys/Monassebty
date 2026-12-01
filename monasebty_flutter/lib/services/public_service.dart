import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../models/listing_model.dart';

class PublicService {
  final ApiClient _client;

  PublicService(this._client);

  Dio get _dio => _client.dio;

  Future<({List<ListingItem> data, PaginationMeta pagination})> getServicesByCategory(
    String category, {
    int page = 1,
    int limit = 12,
    String? city,
    num? budgetMin,
    num? budgetMax,
    String? refundPolicy,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (city != null && city.isNotEmpty) params['city'] = city;
      if (budgetMin != null) params['budgetMin'] = budgetMin;
      if (budgetMax != null) params['budgetMax'] = budgetMax;
      if (refundPolicy != null && refundPolicy.isNotEmpty) {
        params['refundPolicy'] = refundPolicy;
      }

      final res = await _dio.get(
        '/api/public/services/${Uri.encodeComponent(category)}',
        queryParameters: params,
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<ListingItem> data, PaginationMeta pagination})> searchServices({
    required String query,
    String? city,
    String? category,
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final params = <String, dynamic>{
        'query': query,
        'page': page,
        'limit': limit,
      };
      if (city != null && city.isNotEmpty) params['city'] = city;
      if (category != null && category.isNotEmpty && category != 'all') {
        params['category'] = category;
      }

      final res = await _dio.get('/api/public/search', queryParameters: params);
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<ListingItem> data, PaginationMeta pagination})> getDiscountedServices({
    String? category,
    String? city,
    num? budgetMin,
    num? budgetMax,
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'limit': limit};
      if (city != null && city.isNotEmpty) params['city'] = city;
      if (budgetMin != null) params['budgetMin'] = budgetMin;
      if (budgetMax != null) params['budgetMax'] = budgetMax;

      final endpoint = category != null && category.isNotEmpty && category != 'all'
          ? '/api/public/discounts/${Uri.encodeComponent(category)}'
          : '/api/public/discounts';
      final res = await _dio.get(endpoint, queryParameters: params);
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<ListingItem>> getSliders(String category, {String? city}) async {
    try {
      final res = await _dio.get(
        '/api/public/sliders/${Uri.encodeComponent(category)}',
        queryParameters: city != null && city.isNotEmpty ? {'city': city} : null,
      );
      final body = res.data as Map<String, dynamic>;
      return (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<ListingItem>> getRecommendations({int limit = 6}) async {
    try {
      final res = await _dio.get(
        '/api/public/recommendations',
        queryParameters: {'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      return (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<FilterOptions> getFilters() async {
    try {
      final res = await _dio.get('/api/public/filters');
      final body = res.data as Map<String, dynamic>;
      final data = body['data'] is Map ? Map<String, dynamic>.from(body['data'] as Map) : <String, dynamic>{};
      return FilterOptions.fromJson(data);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<List<TrendingItem>> getTrending() async {
    try {
      final res = await _dio.get('/api/public/trending');
      final body = res.data as Map<String, dynamic>;
      return (body['data'] as List? ?? [])
          .map((e) => TrendingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<ServiceDetail> getServiceDetails(String id) async {
    try {
      final res = await _dio.get('/api/public/service/${Uri.encodeComponent(id)}');
      return ServiceDetail.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> checkServiceAvailability(
    String id, {
    String? date,
    String? packageId,
    int quantity = 1,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final payload = <String, dynamic>{'quantity': quantity};
      if (date != null && date.isNotEmpty) payload['date'] = date;
      if (packageId != null && packageId.isNotEmpty) payload['packageId'] = packageId;
      if (startDate != null && startDate.isNotEmpty) payload['startDate'] = startDate;
      if (endDate != null && endDate.isNotEmpty) payload['endDate'] = endDate;

      final res = await _dio.post(
        '/api/public/service/${Uri.encodeComponent(id)}/availability',
        data: payload,
      );
      return (res.data['whatsappLink'] ?? '').toString();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<({List<ListingItem> data, PaginationMeta pagination})> getCardsByType(
    String type, {
    int page = 1,
    int limit = 12,
  }) async {
    try {
      final res = await _dio.get(
        '/api/public/cards/${Uri.encodeComponent(type)}',
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = res.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? [])
          .map((e) => ListingItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final pagination = PaginationMeta.fromJson(
        body['pagination'] is Map ? Map<String, dynamic>.from(body['pagination'] as Map) : null,
      );
      return (data: list, pagination: pagination);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<CardDetail> getCardDetails(String id) async {
    try {
      final res = await _dio.get('/api/public/card/${Uri.encodeComponent(id)}');
      return CardDetail.fromJson(Map<String, dynamic>.from(res.data as Map));
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<Map<String, dynamic>> getEditableCardData(String id) async {
    try {
      final res = await _dio.get('/api/public/card/${Uri.encodeComponent(id)}/edit');
      final body = res.data as Map<String, dynamic>;
      return Map<String, dynamic>.from(body['data'] as Map);
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> checkCardAvailability(
    String id, {
    required String date,
    int quantity = 1,
  }) async {
    try {
      final res = await _dio.post(
        '/api/public/card/${Uri.encodeComponent(id)}/availability',
        data: {'date': date, 'quantity': quantity},
      );
      return (res.data['whatsappLink'] ?? '').toString();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> submitContactInquiry({
    required String name,
    required String phone,
    required String message,
  }) async {
    try {
      final res = await _dio.post(
        '/api/public/contact',
        data: {'name': name, 'phone': phone, 'message': message},
      );
      return (res.data['message'] ?? 'Inquiry submitted successfully').toString();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }

  Future<String> queryChatbot(String query) async {
    try {
      final res = await _dio.post('/api/public/chatbot', data: {'query': query});
      return (res.data['response'] ?? '').toString();
    } catch (e) {
      throw ApiClient.parseError(e);
    }
  }
}
