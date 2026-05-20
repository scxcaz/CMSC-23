import "package:flutter/material.dart";
import "../model/mood_entry.dart";

class MoodEntryProvider with ChangeNotifier {
  final List<MoodEntry> _entries = [];

  // lets other widgets read the entries
  List<MoodEntry> get entries => _entries;

  // adds a new mood entry
  void addEntry(MoodEntry entry) {
    _entries.add(entry);
    notifyListeners();
  }

  // removes a mood entry using its index
  void removeEntry(int index) {
    _entries.removeAt(index);
    notifyListeners();
  }
}