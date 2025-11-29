import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:fitcheck/screens/auth/login_screen.dart';

class AppColors {

  static const MaterialColor primaryGreen = MaterialColor(
    0xFF96C465,
    <int, Color>{
      50: Color(0xFFF0F5E9),
      100: Color(0xFFDAE7CE),
      200: Color(0xFFC0D8B0),
      300: Color(0xFFA6C991),
      400: Color(0xFF96C465),
      500: Color(0xFF86BB45),
      600: Color(0xFF7DAD3F),
      700: Color(0xFF6E9D37),
      800: Color(0xFF5E8C2F),
      900: Color(0xFF4C7323),
    },
  );

  static const MaterialColor secondaryPurple = MaterialColor(
    0xFF8E54BA,
    <int, Color>{
      50: Color(0xFFF4EFF8),
      100: Color(0xFFE4DAEE),
      200: Color(0xFFD2C1E3),
      300: Color(0xFFBEA6D7),
      400: Color(0xFF8E54BA),
      500: Color(0xFF8046AF),
      600: Color(0xFF743FA4),
      700: Color(0xFF663798),
      800: Color(0xFF5A2E8B),
      900: Color(0xFF49217B),
    },
  );

  static const Color lightBackground = Colors.white;
}

class FitCheckApp extends StatelessWidget {
  const FitCheckApp({super.key});

  Color _getFillColor(Set<WidgetState> states) {
    if (states.contains(WidgetState.focused)) {

      return Colors.white.withOpacity(0.7);
    }

    return Colors.white.withOpacity(0.5);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitCheck',

      locale: const Locale('uk'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('uk', ''),
        Locale('en', ''),
      ],

      theme: ThemeData(
        primarySwatch: AppColors.primaryGreen,

        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: AppColors.primaryGreen,
          backgroundColor: AppColors.primaryGreen,
        ).copyWith(
          secondary: AppColors.secondaryPurple,
          primary: AppColors.primaryGreen,
        ),

        scaffoldBackgroundColor: AppColors.primaryGreen,

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.secondaryPurple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: WidgetStateColor.resolveWith(_getFillColor),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.white, width: 2.0),
          ),

          labelStyle: TextStyle(
            color: AppColors.primaryGreen.shade900,
            fontWeight: FontWeight.w600,
          ),

          floatingLabelStyle: TextStyle(
            color: AppColors.primaryGreen.shade900,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),

          prefixIconColor: AppColors.primaryGreen.shade900,
          suffixIconColor: AppColors.primaryGreen.shade900,

          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),

        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.primaryGreen.shade900,
          selectionColor: AppColors.primaryGreen.withOpacity(0.3),
          selectionHandleColor: AppColors.primaryGreen.shade900,
        ),
      ),

      home: const LoginScreen(),

      debugShowCheckedModeBanner: false,
    );
  }
}