import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

const String _themeModePreferenceKey = 'theme_mode';

bool isSupportedPlatform() {
  if (kIsWeb) {
    return false;
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    return true;
  }

  return false;
}

void main() {
  if (isSupportedPlatform()) {
    runApp(
      SouthseaCinemaApp(
        preferences: SharedPreferencesAsync(),
      ),
    );
  } else {
    runApp(const UnsupportedPlatformApp());
  }
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'This app saves bookings with SQLite and is set up to run on '
              'Android only. Stop the app and run it on an Android emulator '
              'or device instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class SouthseaCinemaApp extends StatefulWidget {
  final SharedPreferencesAsync? preferences;

  const SouthseaCinemaApp({
    super.key,
    this.preferences,
  });

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  final ValueNotifier<ThemeMode> _themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.dark,
  );

  @override
  void initState() {
    super.initState();
    if (widget.preferences != null) {
      unawaited(_loadThemeMode());
    }
  }

  Future<void> _loadThemeMode() async {
    final SharedPreferencesAsync? preferences = widget.preferences;
    if (preferences == null) {
      return;
    }

    try {
      final String? savedThemeMode =
          await preferences.getString(_themeModePreferenceKey);

      if (!mounted || savedThemeMode == null) {
        return;
      }

      setState(() {
        _themeMode.value = savedThemeMode == ThemeMode.light.name
            ? ThemeMode.light
            : ThemeMode.dark;
      });
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'shared_preferences',
          context: ErrorDescription('while loading the saved theme mode'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final SharedPreferencesAsync? preferences = widget.preferences;
    if (preferences == null) {
      throw StateError('Theme preferences are unavailable.');
    }

    await preferences.setString(
      _themeModePreferenceKey,
      themeMode.name,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _themeMode.value = themeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Southsea Cinema & Arts Centre',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: cinemaBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cinemaBrand,
          primary: cinemaBrand,
          surface: cinemaSurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cinemaSurface,
          iconTheme: IconThemeData(
            color: cinemaBrand,
          ),
          titleTextStyle: cinemaHeaderStyle,
          elevation: 0,
        ),
      ),
      themeMode: _themeMode.value,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => const BasketView(),
        '/settings': (context) => SettingsView(
              themeMode: _themeMode,
              onThemeModeChanged: setThemeMode,
            ),
      },
    );
  }
}
