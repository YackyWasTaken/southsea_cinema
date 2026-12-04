import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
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

  Booking buildBooking(
    int bookingNumber,
    String summary,
    double total,
  ) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  test('insertBooking stores a booking and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      buildBooking(
        1001,
        '1 x Bee Movie',
        7.50,
      ),
    );

    expect(id, greaterThan(0));

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x Bee Movie');
    expect(bookings[0].total, 7.50);
  });

  test('inserted booking persists after closing and reopening the database',
      () async {
    final Directory temporaryDirectory =
        await Directory.systemTemp.createTemp('southsea_cinema_db_test_');

    try {
      await CinemaDatabase.instance.close();

      final String databasePath = join(temporaryDirectory.path, 'cinema.db');
      Database database = await databaseFactoryFfiNoIsolate.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: CinemaDatabase.instance.createTables,
        ),
      );
      CinemaDatabase.instance.setDatabase(database);

      final int id = await CinemaDatabase.instance.insertBooking(
        buildBooking(
          1001,
          '1 x Bee Movie',
          7.50,
        ),
      );

      await CinemaDatabase.instance.close();

      database = await databaseFactoryFfiNoIsolate.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: CinemaDatabase.instance.createTables,
        ),
      );
      CinemaDatabase.instance.setDatabase(database);

      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      expect(bookings, hasLength(1));
      expect(bookings.single.id, id);
      expect(bookings.single.bookingNumber, 1001);
      expect(bookings.single.summary, '1 x Bee Movie');
      expect(bookings.single.total, 7.50);
    } finally {
      await CinemaDatabase.instance.close();
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('first database access creates the seeded bookings', () async {
    final Directory temporaryDirectory =
        await Directory.systemTemp.createTemp('southsea_cinema_seed_test_');
    final DatabaseFactory factory = databaseFactoryFfiNoIsolate;
    final DatabaseFactory? previousFactory = sqflite.databaseFactoryOrNull;
    final String previousDatabasesPath = await factory.getDatabasesPath();

    try {
      await CinemaDatabase.instance.close();
      sqflite.databaseFactory = factory;
      await factory.setDatabasesPath(temporaryDirectory.path);

      final Database firstDatabase = await CinemaDatabase.instance.database;
      final Database cachedDatabase = await CinemaDatabase.instance.database;
      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      expect(identical(firstDatabase, cachedDatabase), isTrue);
      expect(
        bookings.map((Booking booking) => booking.bookingNumber),
        <int>[1003, 1002, 1001],
      );
      expect(bookings.first.summary, '2 x Bee Movie');
      expect(await CinemaDatabase.instance.getNextBookingNumber(), 1004);
    } finally {
      await CinemaDatabase.instance.close();
      sqflite.databaseFactory = previousFactory;
      await factory.setDatabasesPath(previousDatabasesPath);
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(
      await CinemaDatabase.instance.getNextBookingNumber(),
      1001,
    );

    await CinemaDatabase.instance.insertBooking(
      buildBooking(
        1005,
        'Booking',
        5.0,
      ),
    );

    expect(
      await CinemaDatabase.instance.getNextBookingNumber(),
      1006,
    );
  });

  test('getAllBookings returns highest booking number first', () async {
    await CinemaDatabase.instance.insertBooking(
      buildBooking(
        1001,
        'First',
        5.0,
      ),
    );

    await CinemaDatabase.instance.insertBooking(
      buildBooking(
        1003,
        'Third',
        9.0,
      ),
    );

    await CinemaDatabase.instance.insertBooking(
      buildBooking(
        1002,
        'Second',
        7.0,
      ),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });
}
