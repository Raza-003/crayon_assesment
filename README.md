# Crayon Flutter Assessment

## Project Overview

This project was developed as part of the Flutter Developer assessment for Crayon Infotech.

The application provides a simple vehicle browsing and test drive booking flow. It consists of three main screens:

1. **Product List Screen** – Displays the available vehicles.
2. **Product Details Screen** – Displays vehicle information, highlights, specifications and the test drive booking form.
3. **Preview Screen** – Displays the submitted booking details along with the current device location.

## Features

- Browse available vehicles.
- View vehicle details, highlights and specifications.
- Test drive booking form.
- Name, email and phone number validation.
- Phone number restricted to 10 digits.
- Select a future date, excluding Saturdays and Sundays.
- Upload JPG or PNG images (maximum 5 MB).
- Retrieve current latitude and longitude using device location.
- Preview submitted booking information.

## Requirements

- Flutter SDK 3.47.9 (Stable)
- Dart SDK 3.13.7
- Android Studio or VS Code
- Android SDK
- Android device or emulator

## Flutter SDK Setup

This project uses Flutter **3.47.9 (Stable)**.

1. Download the Flutter SDK from the official Flutter website:

   https://docs.flutter.dev/install

2. Download the Flutter 3.47.9 stable SDK and extract it to a suitable location on your system.

3. Add the Flutter SDK's `bin` directory to your system PATH.

   Example on Windows:

   `C:\src\flutter\bin`

4. Open a new terminal and verify the installation:

```bash
flutter --version
```

5. Check your Flutter development environment:

```bash
flutter doctor
```

6. Install Android Studio and configure the Android SDK if you plan to run the application on Android.

## How to Run

1. Extract the source code ZIP.
2. Open the project in Android Studio or VS Code.
3. Open the terminal in the project directory.
4. Install dependencies:

```bash
flutter pub get
```

5. Connect an Android device or start an emulator.
6. Check connected devices:

```bash
flutter devices
```

7. Run the application:

```bash
flutter run
```

## Generate Release APK

Run the following command:

```bash
flutter build apk --release
```

The generated APK will be available at:

`build/app/outputs/flutter-apk/app-release.apk`

## Location Permission

The application requires location permission to retrieve the device's current latitude and longitude during form submission.

Please enable device location services and grant the required permission when prompted. A physical Android device is recommended for testing GPS functionality.

## Project Structure

```text
lib/
├── global/
│   └── colors.dart
├── model/
│   └── test_drive_model.dart
├── service/
│   └── location_service.dart
├── screens/
│   ├── product_list_screen.dart
│   ├── product_details_screen.dart
│   └── preview_screen.dart
└── widgets/
    └── test_drive_form.dart
```

---

**Developed as part of the Crayon Infotech Flutter Developer Assessment.**
