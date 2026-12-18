import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_config.dart';
import 'core/navigation/app_navigator.dart';
import 'core/services/app_logger.dart';
import 'core/services/session_service.dart';
import 'core/themes/app_theme.dart';
import 'core/themes/theme_provider.dart';
import 'core/utils/window_title.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/doctor_repository.dart';
import 'data/repositories/examination_repository.dart';
import 'data/repositories/options_repository.dart';
import 'data/repositories/patient_repository.dart';
import 'data/repositories/prescription_repository.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      AppLogger.log(
        'flutter_error',
        '${details.exceptionAsString()}\n${details.stack}',
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      AppLogger.log('platform_error', '$error\n$stack');
      return true;
    };

    await AppLogger.init();
    await AppLogger.log('app_start', 'clinic=${AppConfig.clinicType}');

    if (AppConfig.isGynecology) {
      AppColors.applyGynecologyPalette();
    } else if (AppConfig.isOrthopedic) {
      AppColors.applyOrthopedicPalette();
    } else {
      AppColors.applyEyePalette();
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    try {
      await DatabaseHelper.instance.database;
    } catch (e, st) {
      await AppLogger.log('db', 'startup open failed: $e\n$st');
    }

    final session = SessionService();
    await session.init();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => session),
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
  }, (error, stack) {
    AppLogger.log('uncaught', '$error\n$stack');
  });
}

class OphthalmologyClinicApp extends StatefulWidget {
  const OphthalmologyClinicApp({super.key});

  @override
  State<OphthalmologyClinicApp> createState() => _OphthalmologyClinicAppState();
}

class _OphthalmologyClinicAppState extends State<OphthalmologyClinicApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AppLogger.log('app_lifecycle', state.name);
  }

  @override
  Widget build(BuildContext context) {
    // إعادة بناء الثيم فقط. مفتاح الـ Navigator ثابت فلا تُفقد الصفحة الحالية.
    context.watch<ThemeProvider>();
    return MaterialApp(
      navigatorKey: AppNavigator.key,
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
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<SessionService>().isLoggedIn;
    if (loggedIn) return HomeScreen();
    return const LoginScreen();
  }
}
