import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "provider/mood_entry_provider.dart";
import "screens/mood_entries_page.dart";
import "screens/mood_tracker_form_page.dart";

void main() {
  runApp(
    MultiProvider(
      // allows providers to be accessible to the whole app
      providers: [
        ChangeNotifierProvider(
          // updates UI based on changes made
          create: (context) => MoodEntryProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

// root of the app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mood Tracker",
      debugShowCheckedModeBanner: false,

      // shared app design
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.grey,
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.grey,
          foregroundColor: Colors.white,
          centerTitle: true,
          toolbarHeight: 56,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey,
            foregroundColor: Colors.white,
          ),
        ),

        sliderTheme: SliderThemeData(
          activeTrackColor: Colors.grey,
          thumbColor: Colors.grey,
        ),
      ),

      // starts in the mood entries page
      initialRoute: "/",
      routes: {
        "/": (context) => const MoodEntriesPage(),
        "/form": (context) => const MoodTrackerFormPage(),
      },
    );
  }
}
