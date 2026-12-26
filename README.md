# GymRoom 🏋️

GymRoom is a Flutter-based fitness application that helps users create, organize, and share workout plans through collaborative rooms.

## Features

- **Authentication:** User registration and login using Firebase Authentication.
- **User Profiles:** Store and manage user information.
- **Workout Rooms:** Create rooms and join existing rooms using invitation codes.
- **Room Membership:** Support for room administrators and regular members.
- **Workout Schedules:** Create and share workout schedules with room members.
- **Personal Workouts:** Build individual workout plans.
- **Workout Proposals:** Submit workout proposals for administrator review.
- **Exercise Library:** Retrieve exercise information using an external exercise API.
- **Cloud Database:** Store application data using Cloud Firestore.
- **Security:** Protect database operations using Firestore Security Rules.

## Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Provider (State Management)
- External Exercise API

## Project Structure

```text
lib/
├── models/
├── providers/
├── screens/
│   ├── auth/
│   ├── home/
│   └── rooms/
├── services/
└── main.dart
```

## Requirements

Before running the project, make sure you have:

- Flutter SDK installed.
- Dart SDK.
- Android Studio or VS Code.
- An Android emulator or physical Android device.
- A configured Firebase project.

## Installation and Setup

1. Clone or download the project.
2. Open the project directory.
3. Install dependencies:

```bash
flutter pub get
```

4. Configure Firebase for your application and ensure the Firebase configuration files are available.
5. Run the application:

```bash
flutter run
```

## Build APK

To generate a debug APK:

```bash
flutter build apk --debug
```

The generated APK will be located at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Firebase Configuration

GymRoom uses Firebase Authentication and Cloud Firestore.

Make sure the Firebase project is configured correctly and that the required Firestore Security Rules are deployed.

## License

This project was developed as an academic mobile programming project.