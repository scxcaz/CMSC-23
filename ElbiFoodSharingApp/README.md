# Hatid: Elbi Food Sharing App

Hatid is a Flutter and Firebase-based food sharing application created for the Elbi community. The app allows users to share surplus food, browse community pantry posts, manage their own pantry contributions, request or reserve available items, and coordinate food pickup or exchange.

This project was developed as the final team project for **CMSC 23: Mobile Computing**.

## Project Overview

Food waste and food insecurity can exist side by side, especially in student communities. Hatid was designed as a small but meaningful response to that problem: a mobile app where users can post extra food items, discover available shared food, and coordinate exchanges within the community.

The project focuses on practical mobile development concepts, including user authentication, Firebase integration, Firestore-backed data persistence, state management, camera/image handling, location-related features, QR-based exchange confirmation, notifications, and real-device testing.

## Features

### Authentication

* User sign up and login using Firebase Authentication
* Persistent authentication state
* Logout functionality
* Screen flow based on authenticated user state

### User Profile

* User profile display
* Profile editing support
* User tags and profile-related information
* Firestore-backed profile persistence

### Community Pantry

* Displays food-sharing posts from Firestore
* Shows item details such as title, description, expiration, owner information, and status
* Supports loading, empty, and populated states
* Uses Provider for state management
* Updates pantry data through Firestore

### My Pantry

* Allows users to view their own pantry posts
* Filters posts based on the currently logged-in user
* Supports creating and deleting pantry posts
* Uses Firestore as the source of truth for pantry data

### Pantry Post Creation

* Allows users to create food-sharing posts
* Supports adding item details
* Supports image capture or image attachment
* Stores pantry post data in Firestore

### Request and Reserve Flow

* Allows non-owners to request available pantry items
* Allows item owners to reserve requested items
* Prevents users from requesting their own posts
* Updates item status in Firestore
* Supports status values such as available, reserved, completed, and expired

### QR Exchange Flow

* Provides a QR-based flow for confirming food exchange completion
* Allows the giver to generate a QR code
* Allows the receiver to scan the QR code
* Marks valid exchanges as completed
* Displays an error message for invalid scans

### Notifications and Reminders

* Includes notification-related models and screens
* Supports notification settings and reminder-related app behavior
* Uses local notification-related packages for notification functionality

### Location Support

* Includes location provider support
* Uses location-related dependencies for map and location features

## Tech Stack

* **Flutter**
* **Dart**
* **Firebase Authentication**
* **Cloud Firestore**
* **Firebase Storage**
* **Provider**
* **Image Picker**
* **Camera**
* **QR Flutter**
* **Mobile Scanner**
* **Flutter Local Notifications**
* **Google Maps Flutter**
* **Geolocator**
* **Flutter Map**
* **Permission Handler**

## Repository Structure

```text
CMSC-23/
└── ElbiFoodSharingApp/
    ├── README.md
    └── my_app/
        ├── android/
        ├── assets/
        ├── ios/
        ├── lib/
        ├── linux/
        ├── macos/
        ├── test/
        ├── web/
        ├── windows/
        ├── .gitignore
        ├── .metadata
        ├── README.md
        ├── analysis_options.yaml
        ├── devtools_options.yaml
        ├── firebase.json
        ├── pubspec.lock
        └── pubspec.yaml
```

## Main Application Structure

```text
lib/
├── config/
├── models/
│   ├── notification_model.dart
│   ├── post_model.dart
│   ├── reminder_model.dart
│   └── user_model.dart
├── providers/
│   ├── location_provider.dart
│   ├── pantry_provider.dart
│   ├── profile_provider.dart
│   └── tags_provider.dart
├── screens/
│   ├── auth/
│   ├── home/
│   ├── pantry/
│   └── profile/
├── services/
├── theme/
├── utils/
└── main.dart
```

## Folder Descriptions

### `config/`

Contains configuration-related files used by the app.

### `models/`

Contains data models used throughout the application, such as user, pantry post, notification, and reminder models.

### `providers/`

Contains Provider-based state management files. These providers manage app state for pantry posts, user profiles, tags, and location-related behavior.

### `screens/`

Contains the main app screens, grouped by feature area.

* `auth/` contains authentication screens
* `home/` contains home-related screens
* `pantry/` contains community pantry and pantry management screens
* `profile/` contains profile-related screens

### `services/`

Contains service files that handle app logic and external integrations, such as Firebase-related operations.

### `theme/`

Contains styling and theme-related files for maintaining consistent app design.

### `utils/`

Contains helper functions or reusable utility code.

### `main.dart`

The main entry point of the Flutter application.

## Firebase Structure

The app uses Firebase for authentication and backend data persistence.

### Authentication

Firebase Authentication is used for user sign up, login, logout, and authentication state handling.

### Firestore

Cloud Firestore is used to store app data such as users, pantry posts, notification settings, and related records.

Example pantry post fields may include:

```text
id
title
description
ownerUid
ownerName
status
reservedByUid
reservedAt
createdAt
expirationDate
imageUrl or image data
```

Example user/profile fields may include:

```text
uid
email
displayName
profile information
tags
verification or status fields
notification settings
```

## Installation and Setup

### Prerequisites

Make sure the following are installed:

* Flutter SDK
* Dart SDK
* Android Studio or Visual Studio Code
* Firebase project
* Android emulator or physical Android device

### 1. Clone the Repository

```bash
git clone https://github.com/scxcaz/CMSC-23.git
cd CMSC-23/ElbiFoodSharingApp/my_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Make sure the Firebase configuration files are properly added to the project.

For Android, ensure that this file exists:

```text
android/app/google-services.json
```

Also make sure the following Firebase services are enabled in the Firebase Console:

* Firebase Authentication
* Cloud Firestore
* Firebase Storage, if image upload/storage features are used

### 4. Run the App

```bash
flutter run
```

For best results, run the app on a physical Android device when testing camera, QR scanning, location, and notification features.

## Testing Notes

The app was tested using Flutter analyzer checks and real-device testing.

Tested flows include:

* User sign up and login
* Profile loading and editing
* Community pantry display
* Pantry post creation
* User-specific My Pantry display
* Pantry post deletion
* Request and reserve flow
* QR-based exchange completion
* Notification and reminder-related behavior
* Navigation between major app screens
* Firestore persistence after app reloads

## Development Notes

This project was developed collaboratively using GitHub, feature branches, pull requests, and incremental integration.

My main role involved project leadership, integration, repository management, feature planning, pull request review, merge conflict resolution, Firebase/Firestore integration support, and stabilization of major app features.

Key contributions included:

* Set up and maintained the project repository
* Planned the initial app structure and feature responsibilities
* Integrated authentication, profile, pantry, notification, and UI-related work
* Reviewed and repaired complex pull requests while preserving contributor credit
* Resolved merge conflicts involving profile, pantry, and UI files
* Integrated Firestore-backed pantry CRUD functionality
* Implemented and validated user-specific pantry filtering
* Fixed duplicate pantry post display by using Firestore snapshots as the source of truth
* Verified Firebase Authentication, profile behavior, and Firestore persistence after major merges
* Ran analyzer checks and tested the app on a physical Android device

## Known Limitations

Some features were implemented as functional prototypes due to course scope and time constraints.

Known limitations include:

* Some notification and reminder flows may be simplified
* Messaging and coordination features may require further backend integration
* Image handling can be improved with more complete Firebase Storage usage
* QR exchange validation can be strengthened for production use
* Location-related features can be expanded with more polished map and pickup coordination behavior
* Additional moderation or reporting tools would be needed for a production community app

## Future Improvements

Possible improvements include:

* Full real-time messaging for pickup coordination
* More complete Firebase Storage integration for pantry images
* Push notifications for requests, reservations, and pickup updates
* Search and filtering for pantry posts
* Improved item expiration handling
* Stronger QR security and validation
* More detailed user verification
* Admin or moderator tools for safety and quality control
* Better map-based pickup coordination

## Authors

Developed by **CD4L Group 1** for CMSC 23.

Project lead and integrator:

**Sean Castillo**

## License

This project was created for academic purposes.
