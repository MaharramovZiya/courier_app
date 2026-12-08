import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/deliveries/data/repositories/courier_delivery_repository.dart';
import '../features/deliveries/domain/repositories/delivery_repository.dart';
import '../features/deliveries/presentation/providers/delivery_provider.dart';
import '../features/deliveries/presentation/screens/home_screen.dart';
import '../features/settings/presentation/providers/locale_provider.dart';
import '../features/settings/presentation/providers/theme_provider.dart';

/// Composition root wiring repositories, providers, themes, and localization.
class CourierApp extends StatelessWidget {
  const CourierApp({super.key, this.deliveryRepository});

  final DeliveryRepository? deliveryRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider()..loadThemeMode(),
        ),
        ChangeNotifierProvider<LocaleProvider>(
          create: (_) => LocaleProvider()..loadLocale(),
        ),
        ChangeNotifierProvider<DeliveryProvider>(
          create: (_) => DeliveryProvider(
            repository: deliveryRepository ?? CourierDeliveryRepository(),
          )..loadOrders(),
        ),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, _) {
          return MaterialApp(
            title: 'Courier Tracker',
            debugShowCheckedModeBanner: false,
            locale: localeProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: themeProvider.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
