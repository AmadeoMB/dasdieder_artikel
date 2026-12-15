import 'package:dasdieder_artikel/screens/landing_screen.dart';
import 'package:dasdieder_artikel/theme/cetta_theme.dart';
import 'package:dasdieder_artikel/translations/app_translations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: GetMaterialApp(
        title: 'DasDieDer Artikel',
        debugShowCheckedModeBanner: false,
        theme: buildCettaTheme(),
        translations: AppTranslations(),
        locale: const Locale('de', 'DE'),
        fallbackLocale: const Locale('de', 'DE'),
        home: LandingScreen(),
      ),
    );
  }
}
