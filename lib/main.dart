import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'views/splash_screen_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // นำ Project URL และ anon public key จากหน้าเว็บ Supabase ของคุณมาวางแทนที่ด้านล่างนี้
  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(const FlutterFoodTrackerApp());
}

class FlutterFoodTrackerApp extends StatelessWidget {
  const FlutterFoodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Tracker',
      theme: ThemeData(
        textTheme: GoogleFonts.kanitTextTheme(Theme.of(context).textTheme),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF04438)),
        useMaterial3: true,
      ),
      home: const SplashScreenUi(),
    );
  }
}
