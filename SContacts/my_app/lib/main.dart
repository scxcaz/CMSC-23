import "dart:io";

import "package:flutter/material.dart";
import "package:flutter_contacts/flutter_contacts.dart";
import "package:image_picker/image_picker.dart";

void main() {
  runApp(const MyApp());
}

// root widget of the app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // app theme
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "S-Contacts",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101418),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101418),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF4DA3FF),
          foregroundColor: Colors.black,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A2027),
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF4DA3FF), width: 2),
          ),
        ),
      ),
      home: const ContactsPage(),
    );
  }
}

// stateful because the contact list can change
class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  // stores the contacts loaded from the phone
  List<Contact> contacts = [];

  @override
  void initState() {
    super.initState();

    // load contacts as soon as the page opens
    loadContacts();
  }

  Future<void> loadContacts() async {
    // ask permission first because contacts are a protected phone feature
    final status = await FlutterContacts.permissions.request(
      PermissionType.readWrite,
    );

    debugPrint("contacts permission status: $status");

    if (status == PermissionStatus.granted) {
      // get the contacts saved in the phone to display in the app
      final phoneContacts = await FlutterContacts.getAll();

      debugPrint("contacts loaded: ${phoneContacts.length}");

      setState(() {
        // update the list on the screen after contacts are loaded
        contacts = phoneContacts;
      });
    } else {
      debugPrint("contacts permission was not granted");
    }
  }

  Future<void> openAddContactPage() async {
    // open the add contact form and wait until the user goes back
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddContactPage()),
    );

    // reload contacts after returning in case a new contact was added
    loadContacts();
  }

  Future<void> deleteContact(Contact contact) async {
    // ask the user first before deleting anything from the phone
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A2027),
          title: const Text("Delete Contact"),
          content: Text("Delete ${contact.displayName}?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    // stop if the page was closed while waiting for the dialog
    if (!mounted) return;

    // cancel the function if the user did not confirm deletion
    if (shouldDelete != true) return;

    if (contact.id == null) {
      // stop deleting if the contact has no saved phone id
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This contact cannot be deleted")),
      );

      return;
    }

    // delete the contact from the phone contacts using its id
    await FlutterContacts.delete(contact.id!);

    // refresh the list so the deleted contact disappears from the app
    loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("S-Contacts")),
      body: contacts.isEmpty
          ? const Center(
              child: Text(
                "No contacts found",
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                // get one contact from the list using the current index
                final contact = contacts[index];

                // use the display name because it is fetched by default by getAll
                final displayName = contact.displayName;

                final contactName = displayName?.isEmpty ?? true
                    ? "Unnamed Contact"
                    : displayName!;

                return Card(
                  color: const Color(0xFF1A2027),
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF4DA3FF),
                      child: Text(
                        contactName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      contactName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.redAccent,
                      onPressed: () => deleteContact(contact),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddContactPage,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// stateful since the text fields and selected image can change
class AddContactPage extends StatefulWidget {
  const AddContactPage({super.key});

  @override
  State<AddContactPage> createState() => _AddContactPageState();
}

class _AddContactPageState extends State<AddContactPage> {
  // controllers read the current text inside each text field
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  // stores the image taken from the camera for preview in the form
  File? imageFile;

  @override
  void dispose() {
    // dispose controllers so the app can clean them up when the form closes
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();

    super.dispose();
  }

  Future<void> takePicture() async {
    // open the phone camera so the user can take a profile picture
    final image = await ImagePicker().pickImage(source: ImageSource.camera);

    setState(() {
      // store the picture file so it can be displayed in the form
      imageFile = image == null ? null : File(image.path);
    });
  }

  Future<void> saveContact() async {
    // trim removes extra spaces before saving the values
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

    if (firstName.isEmpty || phone.isEmpty) {
      // show a message when the required fields are missing
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("First name and phone number are required"),
        ),
      );

      return;
    }

    // create a contact object using the values from the form
    final newContact = Contact(
      name: Name(first: firstName, last: lastName),
      phones: [Phone(number: phone)],
      emails: email.isEmpty ? [] : [Email(address: email)],
    );

    // save the new contact to the phone contacts
    await FlutterContacts.create(newContact);

    // stop if the page was closed while waiting for the contact to save
    if (!mounted) return;

    // return to the contact list after saving
    Navigator.pop(context);
  }

  // add contact form
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Contact")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: takePicture,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF4DA3FF),
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 62,
                    backgroundColor: const Color(0xFF1A2027),
                    backgroundImage: imageFile == null
                        ? null
                        : FileImage(imageFile!),
                    child: imageFile == null
                        ? const Icon(
                            Icons.camera_alt,
                            size: 42,
                            color: Color(0xFF4DA3FF),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                "tap to add profile picture",
                style: TextStyle(color: Colors.white60),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: firstNameController,
              decoration: const InputDecoration(
                labelText: "First Name *",
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: lastNameController,
              decoration: const InputDecoration(
                labelText: "Last Name",
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number *",
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email Address",
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: saveContact,
                icon: const Icon(Icons.save),
                label: const Text("Save Contact"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4DA3FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
