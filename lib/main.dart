import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() => runApp(GroceryApp(auth: AuthService(StorageService())));

class GroceryApp extends StatelessWidget {
  final AuthService auth;
  const GroceryApp({required this.auth, super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Grocery List',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    locale: const Locale('id', 'ID'),
    supportedLocales: const [Locale('id', 'ID')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SplashScreen(auth: auth),
  );
}
