import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

base class _FailingThemePreferences extends InMemorySharedPreferencesAsync {
  _FailingThemePreferences() : super.empty();

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async {
    throw Exception('preferences unavailable');
  }
}

void main() {
  setUp(() {
    rootBundle.clear();
  });

  test('isSupportedPlatform only supports Android on native platforms', () {
    final TargetPlatform? previousPlatform =
        debugDefaultTargetPlatformOverride;

    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(isSupportedPlatform(), isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(isSupportedPlatform(), isFalse);
    } finally {
      debugDefaultTargetPlatformOverride = previousPlatform;
    }
  });

  testWidgets(
    'UnsupportedPlatformApp explains the Android-only requirement',
    (WidgetTester tester) async {
      await tester.pumpWidget(const UnsupportedPlatformApp());

      expect(
        find.text(
          'This app saves bookings with SQLite and is set up to run on '
          'Android only. Stop the app and run it on an Android emulator '
          'or device instead.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'reports a failure when loading the saved theme mode',
    (WidgetTester tester) async {
      final FlutterExceptionHandler? previousErrorHandler = FlutterError.onError;
      final List<FlutterErrorDetails> reportedErrors = <FlutterErrorDetails>[];
      FlutterError.onError = reportedErrors.add;
      SharedPreferencesAsyncPlatform.instance = _FailingThemePreferences();

      try {
        await tester.pumpWidget(
          SouthseaCinemaApp(
            preferences: SharedPreferencesAsync(),
          ),
        );
        await tester.pumpAndSettle();

        expect(reportedErrors, hasLength(1));
        expect(
          reportedErrors.single.exception.toString(),
          'Exception: preferences unavailable',
        );
        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          ThemeMode.dark,
        );
      } finally {
        FlutterError.onError = previousErrorHandler;
        SharedPreferencesAsyncPlatform.instance = null;
      }
    },
  );

  group('App smoke tests', () {
    testWidgets(
      'SouthseaCinemaApp displays home page with movie cards',
      (WidgetTester tester) async {
        await tester.pumpWidget(const SouthseaCinemaApp());

        // Wait for movies.json to finish loading.
        await tester.pumpAndSettle();

        expect(find.byType(HomeView), findsOneWidget);
        expect(find.text('Southsea Cinema'), findsOneWidget);

        expect(find.byType(MovieCard), findsNWidgets(2));

        expect(find.text('Bee Movie'), findsOneWidget);
        expect(find.text('Shrek'), findsOneWidget);

        expect(find.text('Book'), findsNWidgets(2));
      },
    );

    testWidgets(
      'Booking button opens selected movie and adds ticket to order',
      (WidgetTester tester) async {
        await tester.pumpWidget(const SouthseaCinemaApp());

        // Wait for movies.json to finish loading.
        await tester.pumpAndSettle();

        await tester.tap(find.text('Book').first);
        await tester.pumpAndSettle();

        expect(find.byType(MovieListing), findsOneWidget);

        expect(find.text('91 mins'), findsOneWidget);
        expect(find.text('PG'), findsOneWidget);
        expect(find.text('Screening time: 18:00'), findsOneWidget);
        expect(find.text('Ticket price: £7.50'), findsOneWidget);

        await tester.tap(find.text('Add to order'));
        await tester.pump();

        expect(
          find.text('1 ticket(s) added to order for Bee Movie'),
          findsOneWidget,
        );
      },
    );
  });
}
