import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/mesh_screen.dart';
import 'screens/support_screen.dart';
import 'screens/coping_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/settings_profile_screen.dart';
import 'screens/settings_privacy_screen.dart';
import 'screens/settings_notifications_screen.dart';
import 'screens/settings_about_screen.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase — gracefully falls back if config is still placeholder
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('[Firebase] Initialized successfully');
  } catch (e) {
    debugPrint('[Firebase] Init skipped (placeholder config or error): $e');
    // App still runs using backend API — Firebase disabled gracefully
  }

  final prefs = await SharedPreferences.getInstance();
  final hasCompletedOnboarding = prefs.getBool('hasCompletedOnboarding') ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MentalMeshApp(
        initialRoute: hasCompletedOnboarding ? '/home' : '/onboarding',
      ),
    ),
  );
}

class MentalMeshApp extends StatelessWidget {
  final String initialRoute;
  
  const MentalMeshApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    // Defines the precise Stitch color palette
    const primaryColor = Color(0xFF6E30E8);
    const backgroundColorLight = Color(0xFFF6F6F8);
    
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'MentalMesh',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
            textTheme: GoogleFonts.plusJakartaSansTextTheme(
              Theme.of(context).textTheme,
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              brightness: Brightness.light,
              primary: primaryColor,
              surface: backgroundColorLight,
            ),
            scaffoldBackgroundColor: backgroundColorLight,
            cardTheme: CardThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.white,
              margin: EdgeInsets.zero,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
            textTheme: GoogleFonts.plusJakartaSansTextTheme(
              ThemeData.dark().textTheme,
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              brightness: Brightness.dark,
              primary: primaryColor,
            ),
            cardTheme: CardThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.grey[900],
              margin: EdgeInsets.zero,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          initialRoute: initialRoute,
          routes: {
            '/onboarding': (_) => const OnboardingScreen(),
            '/home': (_) => const HomeScreen(),
            '/journal': (_) => const JournalScreen(),
            '/mesh': (_) => const MeshScreen(),
            '/support': (_) => const SupportScreen(),
            '/coping': (_) => const CopingScreen(),
            '/notifications': (_) => const NotificationsScreen(),
            '/settings': (_) => const SettingsScreen(),
            '/settings_profile': (_) => const SettingsProfileScreen(),
            '/settings_privacy': (_) => const SettingsPrivacyScreen(),
            '/settings_notifications': (_) => const SettingsNotificationsScreen(),
            '/settings_about': (_) => const SettingsAboutScreen(),
          },
        );
      },
    );
  }
}
