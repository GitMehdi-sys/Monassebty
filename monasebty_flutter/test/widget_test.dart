import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:monasebty_app/core/api/api_client.dart';
import 'package:monasebty_app/core/i18n/locale_provider.dart';
import 'package:monasebty_app/data/laayoune_directory.dart';
import 'package:monasebty_app/main.dart';
import 'package:monasebty_app/models/dashboard_models.dart';
import 'package:monasebty_app/models/listing_model.dart';
import 'package:monasebty_app/providers/app_config_provider.dart';
import 'package:monasebty_app/providers/auth_provider.dart';
import 'package:monasebty_app/providers/estimate_provider.dart';
import 'package:monasebty_app/providers/shortlist_provider.dart';

class _MockAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final payload = options.path.contains('filters')
        ? {'data': {'cities': ['Laayoune'], 'categories': ['Wedding Venues'], 'refundPolicies': []}}
        : options.path.contains('recommendations') || options.path.contains('trending')
            ? {'data': []}
            : options.path.contains('check-auth')
                ? {'message': 'Unauthenticated'}
                : {
                    'data': [],
                    'pagination': {'total': 0, 'page': 1, 'pages': 1},
                  };
    final status = options.path.contains('check-auth') ? 401 : 200;
    return ResponseBody.fromString(
      jsonEncode(payload),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('Laayoune directory query filters by category and keyword', () {
    final venues = LaayouneDirectory.queryVendors(category: 'Wedding Venues');
    expect(venues.data.length, 1);
    expect(venues.data.first.title, 'Salle Taj El Aarouss');

    final search = LaayouneDirectory.queryVendors(query: 'chabab');
    expect(search.data.length, 1);
    expect(search.data.first.category, 'Photographers');
  });

  test('Backend JSON models parse accurately', () {
    final listing = ListingItem.fromJson({
      'id': 'svc-1',
      'type': 'service',
      'title': 'Royal Riad',
      'category': 'Wedding Venues',
      'city': 'Lahore',
      'price': 85000,
      'discount': '15% Off',
      'rating': 4.8,
      'reviewCount': 12,
    });
    expect(listing.title, 'Royal Riad');
    expect(listing.price, 85000);
    expect(listing.rating, 4.8);

    final vStats = VendorStats.fromJson({
      'services': {'total': 4, 'published': 3, 'pending': 1, 'rejected': 0},
      'cards': {'total': 2, 'published': 2, 'pending': 0, 'rejected': 0},
      'bookings': {'total': 5, 'pending': 2, 'confirmed': 2, 'completed': 1, 'canceled': 0},
      'earnings': 45000,
    });
    expect(vStats.publishedServices, 3);
    expect(vStats.earnings, 45000);
  });

  testWidgets('MonasebtyApp renders and switches locale FR/AR/EN', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final apiClient = ApiClient();
    apiClient.dio.httpClientAdapter = _MockAdapter();

    final localeProvider = LocaleProvider();
    final configProvider = AppConfigProvider(apiClient);
    final authProvider = AuthProvider(apiClient);
    final estimateProvider = EstimateProvider(apiClient);
    final shortlistProvider = ShortlistProvider();

    await tester.runAsync(() async {
      await localeProvider.init();
      await shortlistProvider.init();
      await authProvider.init();
    });

    await tester.pumpWidget(
      MonasebtyApp(
        localeProvider: localeProvider,
        configProvider: configProvider,
        authProvider: authProvider,
        estimateProvider: estimateProvider,
        shortlistProvider: shortlistProvider,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Monasebty'), findsWidgets);

    await tester.tap(find.text('FR'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(localeProvider.locale, 'fr');

    await tester.tap(find.text('ع'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(localeProvider.locale, 'ar');
    expect(localeProvider.textDirection, TextDirection.rtl);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
