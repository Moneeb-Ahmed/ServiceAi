import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'providers/booking_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fnrifrjfzglomuvhgqok.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZucmlmcmpmemdsb211dmhncW9rIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkyMDEwODksImV4cCI6MjA5NDc3NzA4OX0._Hyqv9CBnN9ELeivpdlx-cSHk4v2--f95xRmAh3cGls',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: const ServiceAIApp(),
    ),
  );
}

/// Global Supabase client — import this in any file that needs DB/Edge access
final supabase = Supabase.instance.client;

class ServiceAIApp extends StatelessWidget {
  const ServiceAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'ServiceAI',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
