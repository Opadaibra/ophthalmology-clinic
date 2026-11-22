import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/themes/app_theme.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/patient_repository.dart';
import 'data/repositories/examination_repository.dart';
import 'data/repositories/prescription_repository.dart';
import 'data/repositories/doctor_repository.dart';
import 'data/repositories/options_repository.dart';
import 'core/themes/theme_provider.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_config.dart';
import 'core/utils/window_title.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.isOrthopedic) {
    AppColors.applyEyePalette();
  }

  // تهيئة SQLite لـ Desktop
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // تهيئة قاعدة البيانات
  await DatabaseHelper.instance.database;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PatientRepository()),
        ChangeNotifierProvider(create: (_) => ExaminationRepository()),
        ChangeNotifierProvider(create: (_) => PrescriptionRepository()),
        ChangeNotifierProvider(create: (_) => DoctorRepository()),
        ChangeNotifierProvider(create: (_) => OptionsRepository()..loadDrugs()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const OphthalmologyClinicApp(),
    ),
  );
  scheduleClinicWindowTitle();
}

class OphthalmologyClinicApp extends StatelessWidget {
  const OphthalmologyClinicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: AppConfig.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: const Locale('ar', 'SA'),
          supportedLocales: const [
            Locale('ar', 'SA'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: LoginScreen(),
        );
      },
    );
  }
}
