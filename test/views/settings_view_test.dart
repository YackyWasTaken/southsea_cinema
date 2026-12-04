import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  late InMemorySharedPreferencesAsync preferencesStore;

  setUp(() {
    rootBundle.clear();
    preferencesStore = InMemorySharedPreferencesAsync.empty();
    SharedPreferencesAsyncPlatform.instance = preferencesStore;
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  testWidgets(
    'defaults to dark and switching to light updates and saves the theme',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        SouthseaCinemaApp(
          preferences: SharedPreferencesAsync(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsView), findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
      expect(
        await SharedPreferencesAsync().getString('theme_mode'),
        'light',
      );
    },
  );

  testWidgets(
    'shows saved light mode and switches back to dark',
    (WidgetTester tester) async {
      preferencesStore = InMemorySharedPreferencesAsync.withData(
        <String, Object>{'theme_mode': 'light'},
      );
      SharedPreferencesAsyncPlatform.instance = preferencesStore;

      await tester.pumpWidget(
        SouthseaCinemaApp(
          preferences: SharedPreferencesAsync(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      expect(
        await SharedPreferencesAsync().getString('theme_mode'),
        'dark',
      );
    },
  );

  testWidgets(
    'falls back to dark mode when the saved theme mode is invalid',
    (WidgetTester tester) async {
      preferencesStore = InMemorySharedPreferencesAsync.withData(
        <String, Object>{'theme_mode': 'sepia'},
      );
      SharedPreferencesAsyncPlatform.instance = preferencesStore;

      await tester.pumpWidget(
        SouthseaCinemaApp(
          preferences: SharedPreferencesAsync(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
    },
  );

  testWidgets(
    'shows an error when saving the theme fails without changing the switch',
    (WidgetTester tester) async {
      final ValueNotifier<ThemeMode> themeMode =
          ValueNotifier<ThemeMode>(ThemeMode.dark);

      await tester.pumpWidget(
        MaterialApp(
          home: SettingsView(
            themeMode: themeMode,
            onThemeModeChanged: (ThemeMode _) async {
              throw Exception('storage unavailable');
            },
          ),
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not save appearance setting: Exception: storage unavailable',
        ),
        findsOneWidget,
      );
      expect(themeMode.value, ThemeMode.dark);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      themeMode.dispose();
    },
  );
}
