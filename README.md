# ToDo

ToDo is a Flutter task-management application designed for gig workers who need to organize assignments, delivery deadlines, and work priorities.

## Problem Statement

Gig workers often manage jobs across multiple platforms and can miss deadlines or lose track of completed work. ToDo provides a focused, mobile-first workspace for creating tasks, setting due dates and priorities, updating lifecycle status, identifying overdue work, and filtering assignments.

## Features

- Email/password authentication with profile initialization
- Create, read, update, and delete tasks
- Three-state task lifecycle: Pending, Not Completed, and Completed
- Low, Medium, and High priorities
- Overdue indicators derived from the due date and status
- Combined priority and status filtering
- Earliest-to-latest due-date sorting with created-at tie-breaking
- Reactive authenticated navigation and account-scoped data
- Loading, empty, filtered-empty, error, and populated dashboard states

## Technology Stack

- Flutter and Dart (`sdk: ^3.12.2`)
- Flutter Riverpod `^3.5.0`
- GoRouter `^18.2.1`
- Firebase Authentication
- Cloud Firestore
- Intl `^0.20.2`
- Flutter Test and Mocktail `^1.0.5`

## Architecture

The project follows Clean Architecture with feature-based separation:

- **Domain:** entities, repository contracts, and use cases
- **Data:** Firestore/Auth models, remote data sources, and repository implementations
- **Presentation:** Riverpod providers, screens, and reusable widgets
- **Core:** routing, theme, constants, errors, providers, and validators
- **Shared:** reusable app widgets

## Folder Structure

```text
lib/
  core/
  features/
    auth/
      data/
      domain/
      presentation/
    splash/
    tasks/
      data/
      domain/
      presentation/
  shared/
test/
  core/
  features/
    auth/
    tasks/
```

## Firebase Setup

1. Create or select a Firebase project.
2. Run:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

3. Enable **Email/Password** in Firebase Authentication.
4. Place platform configuration files locally:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
5. Firebase-generated `lib/firebase_options.dart` is used locally and must not be committed.
6. Deploy security rules:

   ```bash
   firebase deploy --only firestore:rules
   ```

Never commit Firebase configuration files or service-account keys.

## Firestore Structure

```text
users/{uid}
  profile/{profileDocId}
  tasks/{taskId}
```

Each task belongs only to `users/{uid}/tasks/{taskId}`. Firestore rules restrict reads and writes to the authenticated owner and validate task fields, priorities, statuses, and update immutability.

## Installation

```bash
git clone https://github.com/jahnavi-villuri/ToDo-App.git
cd ToDo-App
flutter pub get
```

Configure Firebase before running the app.

## Run

```bash
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

## Quality Checks

```bash
dart format lib test
flutter analyze
flutter test
```

## Screenshots

Screenshots will be added here after the final app is captured on target platforms.

- Login and registration
- Task dashboard
- Create/edit task form
- Combined priority and status filtering

## Future Improvements

- Push notifications and reminder scheduling
- Task search
- Recurring tasks
- Work calendar integration
- Cloud backup and account recovery
- Attachment and location support
