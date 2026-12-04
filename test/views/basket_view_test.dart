import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Movie testMovie = Movie(
  id: 'test-movie',
  title: 'Test Movie',
  synopsis: 'A movie used for testing.',
  ageRating: 'PG',
  runtime: '90 mins',
  screeningTime: '18:00',
  ticketPrice: 7.50,
  imagePath: 'assets/images/test.jpg',
);

void main() {
  setUp(() async {
    BasketRepository.instance.clear();

    sqfliteFfiInit();

    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );

    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  testWidgets(
    'BasketView displays empty message when basket has no items',
    (WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BasketView(),
          ),
        );

        await tester.pumpAndSettle();
      });

      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
      expect(find.text('Past bookings'), findsOneWidget);
      expect(find.text('No bookings yet'), findsOneWidget);
    },
  );

  testWidgets(
    'BasketView renders items and removes item when delete pressed',
    (WidgetTester tester) async {
      const BasketItem item = BasketItem(
        movie: testMovie,
        quantity: 2,
      );

      BasketRepository.instance.addItem(item);

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BasketView(),
          ),
        );

        await tester.pumpAndSettle();
      });

      await tester.pump();

      expect(find.text('Your basket'), findsOneWidget);
      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(find.text('£15.00'), findsWidgets);
      expect(find.text('Checkout'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
    },
  );

  testWidgets(
    'Checkout saves booking and clears the basket',
    (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(
          movie: testMovie,
          quantity: 2,
        ),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(
          const MaterialApp(
            home: BasketView(),
          ),
        );

        await tester.pumpAndSettle();
      });

      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });

      await tester.pump();

      final List<Booking>? bookings = await tester.runAsync(() async {
        return await CinemaDatabase.instance.getAllBookings();
      });

      expect(bookings, isNotNull);

      if (bookings != null) {
        expect(bookings.length, 1);
        expect(bookings[0].bookingNumber, 1001);
        expect(bookings[0].summary, '2 x Test Movie');
        expect(bookings[0].total, 15.00);
      }

      expect(BasketRepository.instance.getItems(), isEmpty);
      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Booking 1001 saved'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
    },
  );

  testWidgets(
    'BasketView displays past bookings newest first',
    (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1001,
            summary: '1 x Test Movie',
            total: 7.50,
            date: '01/01/2026 10:00',
          ),
        );

        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1002,
            summary: '2 x Test Movie',
            total: 15.00,
            date: '02/01/2026 11:00',
          ),
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: BasketView(),
          ),
        );

        await tester.pumpAndSettle();
      });

      await tester.pump();

      expect(find.text('Past bookings'), findsOneWidget);
      expect(find.text('Booking #1002'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(find.text('No bookings yet'), findsNothing);

      final double newestBookingY =
          tester.getTopLeft(find.text('Booking #1002')).dy;

      final double oldestBookingY =
          tester.getTopLeft(find.text('Booking #1001')).dy;

      expect(
        newestBookingY,
        lessThan(oldestBookingY),
      );
    },
  );
}
