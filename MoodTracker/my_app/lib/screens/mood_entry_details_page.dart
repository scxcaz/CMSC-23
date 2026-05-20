import "package:flutter/material.dart";

import "../model/mood_entry.dart";

// shows the full details of one mood entry
class MoodEntryDetailsPage extends StatelessWidget {
  final MoodEntry entry;

  const MoodEntryDetailsPage({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mood Entry Details")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Name: ${entry.name}"),
            const SizedBox(height: 10),

            if (entry.nickname != null) ...[
              Text("Nickname: ${entry.nickname}"),
              const SizedBox(height: 10),
            ],

            Text("Age: ${entry.age}"),
            const SizedBox(height: 10),

            Text("Exercised Today: ${entry.exercisedToday ? "Yes" : "No"}"),
            const SizedBox(height: 10),

            Text("Emotion: ${entry.emotion}"),
            const SizedBox(height: 10),

            Text("Emotion Intensity: ${entry.intensity.toInt()}"),
            const SizedBox(height: 10),

            Text("Weather Today: ${entry.weather}"),
            const SizedBox(height: 10),

            Text(
              "Date and Time: "
              "${entry.dateTime.toLocal().month}/${entry.dateTime.toLocal().day}/${entry.dateTime.toLocal().year} "
              "${entry.dateTime.toLocal().hour}:${entry.dateTime.toLocal().minute.toString().padLeft(2, "0")}",
            ),
          ],
        ),
      ),
    );
  }
}
