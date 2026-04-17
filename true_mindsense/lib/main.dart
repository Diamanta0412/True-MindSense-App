import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initializing Local Database (Privacy-First)
  await Hive.initFlutter();
  await Hive.openBox('mindSenseBox');

  // Initializing notifications (permission,  channels  and scheduling)
  await NotificationService.instance.init();

  runApp(const TrueMindSenseApp());
}

class TrueMindSenseApp extends StatelessWidget {
  const TrueMindSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'True MindSense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.latoTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA), // Soft grey background
      ),
      home: const HomeScreen(), // calling home screen
    );
  }
}
