import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../provider/mood_entry_provider.dart";
import "mood_entry_details_page.dart";

class MoodEntriesPage extends StatelessWidget {
  // stateless since data changing doesn"t happen here but in the provider
  const MoodEntriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // reads the provider
    final moodEntryProvider = context
        .watch<
          MoodEntryProvider
        >(); // listen for any changes in the provider so UI can update without setState()
    final entries = moodEntryProvider.entries;

    return Scaffold(
      appBar: AppBar(title: const Text("Mood Entries")),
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
                // just closes the drawer since already in mood entries
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("Mood Tracker Form"),
              onTap: () {
                // closes the drawer and goes to form page
                Navigator.pop(context);
                Navigator.pushNamed(context, "/form");
              },
            ),
          ],
        ),
      ),
      body:
          entries
              .isEmpty // decides which screen to display based on "entries"
          ? Center(
              // if entries is empty
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("No entries, try adding some!"),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, "/form");
                    },
                    child: const Text("Add Entries"),
                  ),
                ],
              ),
            )
          : ListView.builder(
              // otherwise, show the current entries (iterates through the entries and builds one by one)
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];

                return ListTile(
                  title: Text(entry.name),
                  subtitle: Text(
                    "${entry.dateTime.toLocal().month}/${entry.dateTime.toLocal().day}/${entry.dateTime.toLocal().year} "
                    "${entry.dateTime.toLocal().hour}:${entry.dateTime.toLocal().minute.toString().padLeft(2, "0")}",
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            MoodEntryDetailsPage(entry: entry),
                      ),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      context.read<MoodEntryProvider>().removeEntry(index);
                    },
                  ),
                );
              },
            ),
    );
  }
}
