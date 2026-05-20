# CMSC 23 Exercise 6: Android Features and Utilities I

**Name:** Castillo, Sean Carlo B.  
**Student Number:** 2024-67506  
**Section:** CD-4L  

## Application Description

**S-Contacts** is a simple Flutter contacts application that interacts with the phone’s built-in contacts feature using the `flutter_contacts` package.

The app allows users to:

- view contacts saved on the device
- add a new contact
- delete an existing contact
- take a profile picture using the phone camera
- display the selected profile picture in the add contact form

The first name and phone number fields are required when adding a contact, while the last name and email address fields are optional. Contacts added or deleted through the app are reflected in the phone’s built-in Contacts app.

## Packages Used

- [`flutter_contacts`](https://pub.dev/packages/flutter_contacts)  
  Used to request contacts permission, read phone contacts, create new contacts, and delete contacts.

- [`image_picker`](https://pub.dev/packages/image_picker)  
  Used to open the phone camera and take a profile picture for the contact form.

## Things I Did in the Code

- Created a Flutter application for managing phone contacts.
- Added contact permissions in `AndroidManifest.xml`.
- Requested read and write contact permissions at runtime.
- Loaded and displayed contacts from the phone using `FlutterContacts.getAll()`.
- Used `ListView.builder()` to display contacts dynamically.
- Added a form for creating new contacts.
- Used `TextEditingController` to get input from the form fields.
- Required the first name and phone number before saving a contact.
- Allowed last name and email address as optional fields.
- Created and saved new contacts using `FlutterContacts.create()`.
- Added delete functionality using `FlutterContacts.delete()`.
- Added a confirmation dialog before deleting a contact.
- Used `mounted` checks after asynchronous operations to avoid context-related warnings.
- Added camera support using `image_picker`.
- Displayed the selected profile picture in the add contact form.
- Improved the app interface with a dark theme, contact cards, rounded fields, icons, and a cleaner layout.

## Challenges

One challenge I encountered was working with the updated `flutter_contacts` package API. Some examples from older materials used methods such as `requestPermission()` and `getContacts()`, but the version used in this project required newer methods such as `FlutterContacts.permissions.request()` and `FlutterContacts.getAll()`.

Another challenge was handling nullable values in Dart. Some contact fields, such as the contact ID and display name, could be null, so I had to add proper null checks and fallback values to avoid errors.

I also encountered a `BuildContext` warning after using asynchronous operations. This was fixed by checking `mounted` before using `context` again.

Running the app on an emulator also had limitations, especially when testing contacts and camera features. Because of this, I tested the application on a physical Android device, which made it easier to verify that added and deleted contacts were reflected in the phone’s built-in Contacts app.

## How to Run the App

1. Clone the repository.

   ```bash
   git clone <repository-url>
   ```

2. Open the Flutter project folder.

   ```bash
   cd my_app
   ```

3. Install dependencies.

   ```bash
   flutter pub get
   ```

4. Run the app.

   ```bash
   flutter run
   ```

## Notes

This application was created for CMSC 23 Exercise 6. The profile picture is only displayed in the add contact form and is not saved to the phone’s built-in Contacts app, which is allowed based on the exercise specifications.