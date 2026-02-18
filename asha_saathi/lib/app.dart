// lib/app.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import the initial screen of the application
import 'modules/auth/screens/pin_login_screen.dart';
import 'modules/dashboard/screens/dashboard_screen.dart'; // For routing example

class AshaSaathiApp extends StatelessWidget {
  const AshaSaathiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define the warm, trustworthy color theme from the design requirements.
    final theme = ThemeData(
      primaryColor: const Color(0xFF264653), // Dark Blue
      scaffoldBackgroundColor: const Color(0xFFFEFAE0), // Cream
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF2A9D8F), // Teal
        secondary: Color(0xFFF4A261), // Saffron
        error: Color(0xFFE76F51), // Warm Red for alerts
        background: Color(0xFFFEFAE0), // Cream
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF264653), // Dark Blue
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56), // Ensure buttons are tappable
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      // Set the default fonts as specified: Poppins for headings, Noto Sans for body.
      textTheme: GoogleFonts.notosomeDevanagariTextTheme(
        Theme.of(context).textTheme,
      ).copyWith(
        displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
    );

    return MaterialApp(
      title: 'ASHA Saathi',
      theme: theme,
      debugShowCheckedModeBanner: false,
      // The app always starts at the PIN Login screen for security.
      home: const PinLoginScreen(),
      // Define routes for navigation after login.
      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        // Other routes like '/patient_list', '/reports' would be defined here.
      },
    );
  }
}