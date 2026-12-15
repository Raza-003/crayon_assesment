# Crayon Test Assessment

## About the Project

This project was developed as part of the Flutter Developer assessment for Crayon Infotech.

The app allows users to browse commercial vehicles, check their details and specifications, and book a test drive by filling out a simple form.

## What You Need

Before running the project, make sure you have the following installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android SDK
- An Android device or emulator

## Getting Started

Follow these steps to run the project locally:

1. Extract the source code ZIP file.
2. Open the project folder in Android Studio or VS Code.
3. Open the terminal in the project directory.
4. Run the following command to download the required packages:

```bash
flutter pub get
```

5. Connect an Android device or start an emulator.
6. Check whether Flutter detects your device:

```bash
flutter devices
```

7. Run the application:

```bash
flutter run
```

## Generating the Android APK

To create a release version of the application, run:

```bash
flutter build apk --release
```

Once the build is complete, you can find the APK at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Features

The application includes the following:

- Browse available commercial vehicles.
- View vehicle details, highlights and specifications.
- Fill out the test drive booking form.
- Validate name, email and phone number.
- Restrict phone number input to 10 digits.
- Select a future date, excluding Saturdays and Sundays.
- Attach JPG or PNG images (up to 5 MB).
- Retrieve the device's current location.
- Capture latitude and longitude.
- Display the submitted information on a preview screen.

## Project Structure

The code is organized into separate folders to keep the screens, models, services and reusable widgets easy to manage.

```text
lib/
├── global/
│   └── colors.dart
├── model/
│   └── test_drive_model.dart
├── service/
│   └── location_service.dart
├── screens/
│   ├── product_details_screen.dart
│   └── preview_screen.dart
└── widgets/
    └── test_drive_form.dart
```

## Location Permission

The app needs access to the device's location to capture the current latitude and longitude when submitting a test drive request.

When prompted, allow location access and make sure the device's location service is enabled.

If the location cannot be retrieved, the app should display an appropriate error message.

## A Few Things to Make Sure

- Make sure location services are enabled when testing the booking flow.
- Grant the required location permission.
- A physical Android device is recommended for testing GPS functionality.
