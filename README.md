# Southsea Cinema

A Flutter coursework app for browsing Southsea Cinema film listings and managing ticket bookings locally. The app is currently set up to run on Android.

## Features

- Browse the bundled movie listings, currently *Bee Movie* and *Shrek*, with poster images and screening information.
- Open a movie to view its synopsis, runtime, age rating, screening time, and ticket price. Choose between one and five tickets and add them to the order.
- Review basket items, remove items, see the total, and check out.
- View past bookings underneath the basket on the **My Basket** page. Checkout saves a booking to the local SQLite database and clears the basket. A newly created database is initialized with three example bookings.
- Switch between Light and Dark mode in **My Settings**. The selected mode is saved and restored when the app is reopened; Dark is the default when no preference has been saved.

## Screenshots

> Screenshot placeholder — Android home screen with the movie listings.

> Screenshot placeholder — Movie details and ticket quantity selection.

> Screenshot placeholder — My Basket page showing the order and past bookings.

> Screenshot placeholder — My Settings page showing the theme control.

## Requirements

- Flutter SDK with Android development tooling configured.
- An Android emulator or physical Android device.
- Developed and tested with Flutter 3.47.5 and Dart 3.13.4.

## Setup

Clone the repository and enter the project directory:

```bash
git clone <https://github.com/YackyWasTaken/southsea_cinema.git>
cd southsea_cinema
```

Check that Flutter and the Android toolchain are available, then fetch the project dependencies:

```bash
flutter doctor
flutter pub get
```

## Run on Android

Start an Android emulator or connect an Android device, then list available devices:

```bash
flutter devices
```

Run the app on the Android device, replacing the placeholder with its listed device ID:

```bash
flutter run -d <android-device-id>
```

The app entry point only enables the cinema app on Android. On other platforms it displays an unsupported-platform message.

## Run the tests

Run the full automated test suite from the project root:

```bash
flutter test
```

The suite includes tests for models, repositories, SQLite database behavior, basket and settings views, and the app's movie-booking flow.

## Project structure

```text
assets/
  data/                 Bundled movie data
  images/               Movie poster images
lib/
  database/             SQLite database access
  models/               Movie, basket, and booking models
  repositories/         Movie and basket data access
  views/                Home, movie, basket, and settings screens
  widgets/              Reusable UI components
  constants.dart        Shared app colors and text styles
  main.dart             App entry point, theme, and routes
test/
  database/
  models/
  repositories/
  views/
  widgets/
  widget_test.dart
```
