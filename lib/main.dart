import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bloquea la app en formato vertical (retrato) en el celular
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const CuentasClarasApp());
}

class CuentasClarasApp extends StatelessWidget {
  const CuentasClarasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CuentasClaras',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E437A),
          primary: const Color(0xFF1E437A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD9E6F7),
          foregroundColor: Color(0xFF102A43),
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
