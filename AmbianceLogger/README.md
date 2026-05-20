# Ambient Noise, Motion, and Location Logger

**Name:** Castillo, Sean Carlo B.  
**Student Number:** 2024-67506  
**Section:** CD-4L  

## Application Description

This Flutter application is an ambient noise, motion, and location logger created for CMSC 23: Mobile Development. The app records ambient audio while also tracking the user's current location and device motion intensity during the recording session.

When the app starts, it asks for the necessary microphone and location permissions. The user can then start a recording, stop it anytime, and save the log in the app. Each saved log contains the audio file path, recording timestamp, location coordinates, and average motion intensity measured from the start to the end of the recording.

The app also allows saved recordings to be played back. Only one recording can play at a time, and playback cannot overlap with a new recording session. The user interface reflects whether the app is currently recording, playing back audio, or ready to record. The app uses a dark minimalist theme for a cleaner and more polished user experience.

## Things I Did in the Code

- Implemented microphone permission handling using the `record` package.
- Implemented location permission handling and real-time location tracking using the `geolocator` package.
- Used `sensors_plus` to listen to accelerometer data every 250 milliseconds.
- Computed motion intensity using the vector magnitude formula: `sqrt(x² + y² + z²)`.
- Tracked motion intensity values only while a recording session is active.
- Computed the average motion intensity after the user stops recording.
- Marked logs with an average motion intensity of at least `15` as high intensity.
- Used `path_provider` to save audio files in the app's local documents directory.
- Created an `AmbienceLog` model to represent each saved recording.
- Used `provider` for managing recording state, playback state, and saved logs.
- Implemented audio playback using the `audioplayers` package.
- Prevented playback and recording from overlapping.
- Ensured only one saved recording can play at a time.
- Added UI feedback for permission status, recording status, playback status, location, and motion intensity.
- Improved the user interface with a dark, minimalist, card-based design.
- Added documentation comments in the code to explain important implementation parts.

## Challenges

One challenge I encountered was handling permissions properly. At first, the app only asked for microphone permission and did not ask for location permission because the location service check happened before the permission request. I fixed this by improving the location permission flow so the app checks and requests permission first, then verifies whether location services are enabled.

Another challenge was working with real-time streams. The app needed to listen to both location updates and accelerometer updates, so I had to use `StreamSubscription` objects and properly cancel them in `dispose()` to avoid unnecessary background work or memory leaks.

Computing motion intensity also required careful handling because the app should only average motion values during an active recording session. To solve this, I reset the motion sum and count whenever recording starts, then added new motion intensity values only while recording is active.

I also had to make sure that recording and playback did not overlap. This required checking the current app state before starting a recording or playing a saved log. If playback is active, recording is blocked, and if recording is active, playback is blocked.

Finally, polishing the UI was another challenge because I wanted the app to look cleaner while still keeping the code understandable. I organized the interface using reusable helper widgets for the status card, information cards, recording cards, and empty recording state.

## Packages Used

- `provider: ^6.1.5+1`
- `sensors_plus: ^7.0.0`
- `geolocator: ^14.0.2`
- `record: ^6.2.0`
- `path_provider: ^2.1.5`
- `audioplayers: ^6.6.0`

## How to Run the App

1. Clone the repository.

        git clone <repository-url>

2. Navigate to the Flutter project folder.

        cd my_app

3. Install dependencies.

        flutter pub get

4. Run the app on a physical Android device.

        flutter run

A physical Android device is recommended because audio recording may not work properly on the emulator.

## Required Android Permissions

The following permissions were added in `android/app/src/main/AndroidManifest.xml`:

    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

The app also uses a minimum SDK version of `23` in `android/app/build.gradle.kts`.

## Notes

Audio recording and playback behavior may vary when tested on an emulator. The app was tested on a physical Android device to better verify microphone recording, location tracking, motion sensing, and playback behavior.