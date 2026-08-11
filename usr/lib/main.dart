import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/pin_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final hasPin = prefs.getString('user_pin') != null;

  runApp(MyApp(hasPin: hasPin));
}

class MyApp extends StatelessWidget {
  final bool hasPin;

  const MyApp({super.key, required this.hasPin});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Моят Портфейл',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const PinScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
