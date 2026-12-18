import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ophthalmology_clinic/core/services/session_service.dart';
import 'package:ophthalmology_clinic/core/themes/theme_provider.dart';
import 'package:ophthalmology_clinic/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    final session = SessionService();
    await session.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SessionService>.value(value: session),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const OphthalmologyClinicApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
