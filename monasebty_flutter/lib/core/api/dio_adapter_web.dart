import 'package:dio/dio.dart';
import 'package:dio_web_adapter/dio_web_adapter.dart';

Future<void> configureDioPlatform(Dio dio, String trustedOrigin) async {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}
