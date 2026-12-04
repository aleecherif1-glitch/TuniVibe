import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const TuniVibeApp());
}

class TuniVibeApp extends StatefulWidget {
  const TuniVibeApp({super.key});

  @override
  State<TuniVibeApp> createState() => _TuniVibeAppState();
}

class _TuniVibeAppState extends State<TuniVibeApp> {
  late final TuniVibeState _appState;
  late final Future<void> _initialization;

  @override
  void initState() {
    super.initState();

    _appState = TuniVibeState();
    _initialization = _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const wine = Color(0xFF722F45);
    const gold = Color(0xFFD6A044);
    const cream = Color(0xFFF7F0E8);
    const brown = Color(0xFF49352D);
    const white = Color(0xFFFFFFFF);
    const border = Color(0xFFE8DDD3);

    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'TuniVibe',

          debugShowCheckedModeBanner: false,

          locale: Locale(_appState.languageCode),

          supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],

          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          theme: ThemeData(
            useMaterial3: true,

            scaffoldBackgroundColor: cream,

            colorScheme: ColorScheme.fromSeed(
              seedColor: wine,
              primary: wine,
              secondary: gold,
              surface: white,
              onSurface: brown,
            ),

            fontFamily: 'Roboto',

            cardTheme: CardThemeData(
              color: white,
              elevation: 2,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: border),
              ),
            ),

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: white,

              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 14,
              ),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: border),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: border),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: wine, width: 1.6),
              ),
            ),

            chipTheme: const ChipThemeData(
              backgroundColor: white,
              selectedColor: wine,

              labelStyle: TextStyle(color: brown, fontWeight: FontWeight.w600),

              secondaryLabelStyle: TextStyle(
                color: white,
                fontWeight: FontWeight.w700,
              ),

              side: BorderSide(color: border),

              shape: StadiumBorder(),
            ),

            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: wine,
                foregroundColor: white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),

                minimumSize: const Size(0, 48),

                animationDuration: const Duration(milliseconds: 180),
              ),
            ),

            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: wine,

                side: const BorderSide(color: wine),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),

                minimumSize: const Size(0, 46),

                animationDuration: const Duration(milliseconds: 180),
              ),
            ),

            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: wine,

                animationDuration: const Duration(milliseconds: 180),
              ),
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: cream,
              foregroundColor: brown,
              elevation: 0,
              centerTitle: false,
            ),

            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: white,
              indicatorColor: cream,
              elevation: 8,

              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);

                return IconThemeData(color: selected ? wine : brown, size: 22);
              }),

              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);

                return TextStyle(
                  color: selected ? wine : brown,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                );
              }),
            ),

            iconTheme: const IconThemeData(color: brown),
            dividerTheme: const DividerThemeData(color: border, thickness: 1),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: brown,
              contentTextStyle: const TextStyle(color: white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              behavior: SnackBarBehavior.floating,
            ),

            dialogTheme: DialogThemeData(
              backgroundColor: white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          home: SplashScreen(
            appState: _appState,
            initialization: _initialization,
          ),
        );
      },
    );
  }
}
