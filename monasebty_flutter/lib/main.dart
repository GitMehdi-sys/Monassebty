import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/api/api_client.dart';
import 'core/i18n/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_config_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/estimate_provider.dart';
import 'providers/shortlist_provider.dart';
import 'screens/shell/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final apiClient = ApiClient();
  final localeProvider = LocaleProvider();
  final configProvider = AppConfigProvider(apiClient);
  final authProvider = AuthProvider(apiClient);
  final estimateProvider = EstimateProvider(apiClient);
  final shortlistProvider = ShortlistProvider();

  await Future.wait([
    localeProvider.init(),
    shortlistProvider.init(),
  ]);
  await configProvider.init();
  await authProvider.init();
  if (authProvider.isAuthenticated) {
    await estimateProvider.fetchEstimation();
  }

  runApp(
    MonasebtyApp(
      localeProvider: localeProvider,
      configProvider: configProvider,
      authProvider: authProvider,
      estimateProvider: estimateProvider,
      shortlistProvider: shortlistProvider,
    ),
  );
}

class MonasebtyApp extends StatelessWidget {
  final LocaleProvider localeProvider;
  final AppConfigProvider configProvider;
  final AuthProvider authProvider;
  final EstimateProvider estimateProvider;
  final ShortlistProvider shortlistProvider;

  const MonasebtyApp({
    super.key,
    required this.localeProvider,
    required this.configProvider,
    required this.authProvider,
    required this.estimateProvider,
    required this.shortlistProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider.value(value: configProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: estimateProvider),
        ChangeNotifierProvider.value(value: shortlistProvider),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, loc, _) {
          return MaterialApp(
            title: 'Monasebty · مناسبتي',
            debugShowCheckedModeBanner: false,
            locale: loc.flutterLocale,
            supportedLocales: const [
              Locale('en'),
              Locale('fr'),
              Locale('ar'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.build(loc.locale),
            builder: (context, child) {
              return Directionality(
                textDirection: loc.textDirection,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const MainShellScreen(),
          );
        },
      ),
    );
  }
}
