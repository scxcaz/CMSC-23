# CMSC 23 Mobile Development Projects

This repository is a personal archive of my selected projects from **CMSC 23: Mobile Computing**.

It contains copies of my Flutter mobile development exercises and final project work, organized in one place for backup, reference, and future review. These projects cover different parts of mobile app development, including state management, navigation, device feature integration, data persistence, Firebase, user authentication, Firestore, Firebase Storage, and team-based app development.

## Projects Included

### Mood Tracker

A Flutter mood tracking application created for practicing state management, routing, and navigation.

The app allows users to create mood entries, view saved entries, and inspect individual mood details. This project helped me understand how data can move between screens and how app state can be managed cleanly in Flutter.

### S-Contacts

A Flutter contacts application that integrates with Android device features.

The app can access the phone’s contacts, display saved contacts, add new contacts, delete contacts, and use the camera for a profile picture preview. This project focused on permissions, device APIs, nullable data handling, and real-device testing.

### Ambiance Logger

A Flutter application that records ambient noise, motion, and location data.

The app uses the microphone, accelerometer, and location services to create saved logs. It also supports audio playback for recorded logs. This project helped me work with multiple device features at the same time while managing permissions, streams, and saved app data.

### Expense Tracker

A Firebase-powered Flutter expense tracking application with user authentication.

The app allows users to sign up, sign in, sign out, and manage their own expense records. Expenses are stored in Cloud Firestore and linked to the signed-in user, so each account only sees its own records. This project includes Firebase Authentication, Firestore data persistence, CRUD operations, validation, providers, and a polished minimalist UI.

### Elbi Food Sharing App

A Flutter and Firebase food sharing application created as the CMSC 23 final team project.

The app is designed to support community-based food sharing through user authentication, profile management, pantry posting, community pantry browsing, notification settings, QR-related features, location-aware functionality, and Firestore-backed data persistence. This project served as a larger integration-focused application that combined Firebase Authentication, Cloud Firestore, Firebase Storage, Provider state management, image handling, and multi-screen Flutter navigation.

## Repository Structure

```text
CMSC-23/
  MoodTracker/
    my_app/
    README.md

  SContacts/
    my_app/
    README.md

  AmbianceLogger/
    my_app/
    README.md

  ExpenseTracker/
    my_app/
    README.md

  ElbiFoodSharingApp/
    my_app/
    README.md
```

Each project folder contains its own Flutter application inside `my_app/`, along with the original project README for that exercise or project.

## Tech Stack

* Flutter
* Dart
* Provider
* Firebase Authentication
* Cloud Firestore
* Firebase Storage
* Android device APIs
* Flutter plugins for contacts, camera, audio, sensors, location, and QR-related functionality

## How to Run a Project

1. Open a terminal inside the project’s `my_app` folder.

Example:

```bash
cd MoodTracker/my_app
```

2. Install the dependencies.

```bash
flutter pub get
```

3. Run the app.

```bash
flutter run
```

For projects that use Android device features, running on a physical Android phone is recommended.

For Firebase-based projects, make sure the required Firebase configuration files are present before running the app.

## Notes

This repository is for personal backup and organization. The projects were originally created as separate course exercises and project repositories, but this repository gathers selected final versions in one place.

Some generated Flutter files and local machine-specific files are ignored through the root `.gitignore` to keep the repository cleaner. Firebase-related Android setup files needed for the Firebase-based apps are kept so the projects can still run properly after cloning.