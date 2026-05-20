// FROM EXERCISE 4

import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../model/mood_entry.dart";
import "../provider/mood_entry_provider.dart";

// mood tracker screen
class MoodTrackerFormPage extends StatefulWidget {
  const MoodTrackerFormPage({super.key});

  @override
  State<MoodTrackerFormPage> createState() => _MoodTrackerFormPageState();
}

class _MoodTrackerFormPageState extends State<MoodTrackerFormPage> {
  // key for controlling the form
  final _formKey = GlobalKey<FormState>();

  // input value holders
  String _name = "";
  String _nickname = "";
  String _age = "";
  bool _exercised = true; // default val

  // emotion options
  static final List<String> _emotions = [
    "Joy",
    "Sadness",
    "Disgust",
    "Fear",
    "Anger",
    "Anxiety",
    "Embarrassment",
    "Envy",
  ];

  String _emotion = "Joy"; // default val
  double _intensity = 5.0; // default val

  // weather options
  static final List<String> _weatherOptions = [
    "Sunny",
    "Rainy",
    "Stormy",
    "Hailing",
    "Snowy",
    "Cloudy",
    "Foggy",
    "Partly Cloudy",
  ];

  String _weather = "Sunny";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // basic app layout (app bar + body)
      appBar: AppBar(title: const Text("Mood Tracker Form")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        // makes everything scrollable
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // simple title for the form
                Center(
                  child: Text(
                    "Mood Tracker",
                    style: const TextStyle(
                      fontFamily: "Orbitron",
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // name field
                TextFormField(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),

                    labelText: "Name",

                    prefixIcon: const Icon(
                      Icons.star_border,
                      color: Colors.black,
                    ),
                  ),

                  // validates input
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter your name";
                    }
                    return null;
                  },

                  // stores name input
                  onChanged: (value) {
                    _name = value;
                  },
                ),

                const SizedBox(height: 20),

                // nickname field
                TextFormField(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: "Nickname",

                    prefixIcon: const Icon(
                      Icons.star_border,
                      color: Colors.black,
                    ),
                  ),

                  // stores nickname input
                  onChanged: (value) {
                    _nickname = value;
                  },
                ),

                const SizedBox(height: 20),

                // row for age & exercised today
                Row(
                  children: [
                    // age field
                    Expanded(
                      child: TextFormField(
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: "Age",

                          prefixIcon: const Icon(
                            Icons.star_border,
                            color: Colors.black,
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your age";
                          }

                          final int? parsedAge = int.tryParse(value);

                          if (parsedAge == null || parsedAge <= 0) {
                            return "Age must be a num > 0";
                          }

                          return null;
                        },

                        // stores age input
                        onChanged: (value) {
                          _age = value;
                        },
                      ),
                    ),

                    const SizedBox(width: 10),

                    // exercised today
                    Expanded(
                      child: Row(
                        children: [
                          const Text("Exercised today"),
                          const SizedBox(width: 10),

                          Switch(
                            value: _exercised,

                            // updates when the switch is toggled
                            onChanged: (value) {
                              setState(() {
                                _exercised = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // emotion
                const Text(
                  "Current Emotion",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Row(
                  // two-column layout
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // left column
                    Expanded(
                      child: Column(
                        children: _emotions.sublist(0, 4).map((emotion) {
                          return RadioListTile<String>(
                            title: Text(emotion),
                            value: emotion,
                            groupValue: _emotion,
                            onChanged: (value) {
                              setState(() {
                                _emotion = value!;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    // right column
                    Expanded(
                      child: Column(
                        children: _emotions.sublist(4).map((emotion) {
                          return RadioListTile<String>(
                            title: Text(emotion),
                            value: emotion,
                            groupValue: _emotion,
                            onChanged: (value) {
                              setState(() {
                                _emotion = value!;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // emotion intensity
                const Text(
                  "Emotion Intensity",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                // current slider value
                Center(
                  child: Text(
                    _intensity.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // slider for emotion intensity
                Slider(
                  value: _intensity,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: _intensity.toInt().toString(),
                  onChanged: (value) {
                    setState(() {
                      _intensity = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // weather today
                const Text(
                  "Weather Today",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                // dropdown for weather
                DropdownButtonFormField<String>(
                  value: _weather,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),

                  items: _weatherOptions.map((weather) {
                    return DropdownMenuItem(
                      value: weather,
                      child: Text(weather),
                    );
                  }).toList(),

                  onChanged: (value) {
                    setState(() {
                      _weather = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final MoodEntry newEntry = MoodEntry(
                            name: _name,
                            nickname: _nickname.trim().isEmpty
                                ? null
                                : _nickname,
                            age: int.parse(_age),
                            exercisedToday: _exercised,
                            emotion: _emotion,
                            intensity: _intensity,
                            weather: _weather,
                            dateTime: DateTime.now(),
                          );

                          context.read<MoodEntryProvider>().addEntry(newEntry);

                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Save"),
                    ),

                    const SizedBox(width: 20),

                    ElevatedButton(
                      onPressed: () {
                        _formKey.currentState!.reset();

                        setState(() {
                          _name = "";
                          _nickname = "";
                          _age = "";

                          _exercised = true;
                          _emotion = "Joy";
                          _intensity = 5;
                          _weather = "Sunny";
                        });
                      },
                      child: const Text("Reset"),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.grey),
              child: Center(
                child: Text(
                  'Mood Tracker Menu',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            ListTile(
              title: const Text("Mood Entries"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, "/");
              },
            ),
            ListTile(
              title: const Text("Mood Tracker Form"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
