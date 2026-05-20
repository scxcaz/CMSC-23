# Expense Tracker with User Authentication

**Castillo, Sean Carlo B.**  
**2024-67506**  
**CD-4L**

## Application Description

Expense Tracker with User Authentication is a Flutter mobile application that allows users to create an account, sign in, sign out, and manage their own personal expense records.

This project improves the previous Expense Tracker application by adding Firebase Authentication. Users can sign up using their first name, last name, email address, and password. The app stores the user's first name, last name, and email address in Cloud Firestore, but does not store the password. Password handling is managed by Firebase Authentication.

Once signed in, users can add, view, edit, and delete their own expenses. Each expense is connected to the signed-in user's Firebase UID, so the app only displays the expenses created by the current user. This makes the app more personalized and secure compared to the previous version.

The app also keeps the premium minimalist old-money inspired design from the previous exercise, using warm ivory backgrounds, deep green accents, muted gold highlights, rounded cards, and clean form layouts.

## Things I Did in the Code

- Continued the previous Flutter Expense Tracker application
- Added Firebase Authentication using the `firebase_auth` package
- Enabled email and password authentication through Firebase
- Created a Firebase authentication service to handle sign up, sign in, sign out, and auth state changes
- Created an authentication provider to separate authentication logic from the UI
- Added an authentication wrapper that switches between the sign-in screen and the expense list based on the user's login status
- Created a sign-in screen with email and password fields
- Created a sign-up screen with first name, last name, email, and password fields
- Added validation for the sign-in and sign-up forms
- Validated email address format
- Validated password requirements:
  - at least 6 characters
  - at least one lowercase letter
  - at least one uppercase letter
  - at least one digit
  - at least one special character
- Required first name and last name during sign up
- Stored user profile data in Firestore under the `users` collection
- Saved first name, last name, email, and creation timestamp in Firestore
- Made sure the password is not stored in Firestore
- Added sign-out functionality through the expense list screen
- Updated the `Expense` model to include a `userId` field
- Updated expense creation so each new expense is linked to the signed-in user's Firebase UID
- Updated Firestore expense queries so users only see their own expenses
- Preserved the add, view, edit, and delete expense features from the previous exercise
- Maintained the separated project structure for models, providers, services, screens, and theme files
- Kept the premium minimalist UI design consistent across authentication and expense screens

## Challenges

One of the main challenges was connecting Firebase Authentication to the existing Expense Tracker app without breaking the features from the previous exercise. Since the app already had Firestore-based expense management, I had to carefully add authentication while keeping the previous CRUD functionality working.

Another challenge was handling the sign-up flow. Firebase automatically signs in a user after creating an account, but I wanted the app to return the user to the sign-in screen after successful registration. I solved this by signing the user out after their account and Firestore profile were created, then showing a message that they should sign in.

I also encountered a Firestore query issue when filtering expenses by user and sorting them by creation date. The query required a Firestore composite index. To avoid relying on an extra index setup, I adjusted the Firestore query to filter by `userId` only and handled sorting locally in the app instead.

Another challenge was making sure users only saw their own expenses. I solved this by adding a `userId` field to each expense and updating the expense stream to fetch only the documents owned by the signed-in user.

Form validation was also an important part of the exercise. The password validation had several requirements, so I implemented separate checks for length, lowercase letters, uppercase letters, digits, and special characters. This made the sign-up form more helpful and aligned with the exercise specifications.

Lastly, I had to make sure the authentication screens still matched the visual design of the previous app. I reused the existing theme so the sign-in and sign-up screens felt like part of the same polished application instead of separate default Flutter screens.

## Features

- User sign up
- User sign in
- User sign out
- Firebase Authentication integration
- Firestore user profile storage
- First name and last name storage
- Email storage
- Password validation
- Email validation
- User-specific expense records
- Add expenses
- View expense details
- Edit expenses
- Delete expenses
- Real-time Firestore updates
- Premium minimalist user interface

## Tech Stack

- Flutter
- Dart
- Firebase
- Firebase Authentication
- Cloud Firestore
- Provider

## Project Structure

```text
lib/
  models/
    expense_model.dart
  providers/
    auth_provider.dart
    expense_provider.dart
  screens/
    auth_wrapper.dart
    expense_detail_screen.dart
    expense_form_screen.dart
    expense_list_screen.dart
    signin_screen.dart
    signup_screen.dart
  services/
    firebase_auth_service.dart
    firebase_expense_service.dart
  theme/
    app_theme.dart
  widgets/
  firebase_options.dart
  main.dart
```

## How to Run the Application

1. Clone the repository.

```bash
git clone <repository-url>
```

2. Navigate to the Flutter project folder.

```bash
cd my_app
```

3. Install the dependencies.

```bash
flutter pub get
```

4. Run the application.

```bash
flutter run
```

## Notes

This project uses Firebase Authentication and Cloud Firestore. The app requires Firebase to be configured properly before running.

The `firebase_options.dart` file is not included in the repository because it is added to `.gitignore` as required in the previous exercise. The app also uses `google-services.json` for Android Firebase configuration.

For this exercise, the password is only used by Firebase Authentication and is not stored manually in Firestore.