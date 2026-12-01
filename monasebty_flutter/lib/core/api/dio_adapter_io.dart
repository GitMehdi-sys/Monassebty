import 'dart:io';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

Future<void> configureDioPlatform(Dio dio, String trustedOrigin) async {
  CookieJar jar;
  try {
    final appDocDir = await getApplicationDocumentsDirectory();
    final cookieDir = Directory('${appDocDir.path}/.monasebty_cookies');
    if (!cookieDir.existsSync()) {
      cookieDir.createSync(recursive: true);
    }
    jar = PersistCookieJar(storage: FileStorage(cookieDir.path));
  } catch (_) {
    jar = CookieJar();
  }

  dio.interceptors.removeWhere((i) => i is CookieManager);
  dio.interceptors.add(CookieManager(jar));

  dio.options.headers['Origin'] = trustedOrigin;
  dio.options.headers['Referer'] = '$trustedOrigin/';
}
