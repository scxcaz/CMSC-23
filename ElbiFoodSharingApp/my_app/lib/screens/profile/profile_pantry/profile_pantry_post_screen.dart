import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../models/post_model.dart';
import '../../../providers/pantry_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/tags_provider.dart';
import '../widgets/profile_pantry/pantry_location_picker.dart';
import '../widgets/profile_tags/tags_section.dart';

class ProfilePantryPost extends StatelessWidget {
  final PantryPost? post;

  const ProfilePantryPost({super.key, this.post});

  @override
  Widget build(BuildContext context) {
    return _ProfilePantryPostView(post: post);
  }
}

class _ProfilePantryPostView extends StatefulWidget {
  final PantryPost? post;

  const _ProfilePantryPostView({this.post});

  @override
  State<_ProfilePantryPostView> createState() => _ProfilePantryPostViewState();
}

class _ProfilePantryPostViewState extends State<_ProfilePantryPostView> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  static const int maxDescriptionLength = 150;

  DateTime? expirationDate;
  XFile? _image;
  LocationResult? _location;

  final ImagePicker _picker = ImagePicker();

  bool get isEdit => widget.post != null;

  // local tag state for the selected pantry post tags
  List<String> dietaryTags = [];
  List<String> interestTags = [];

  @override
  void initState() {
    super.initState();

    // prefill the form when editing an existing pantry post
    if (isEdit) {
      final post = widget.post!;

      _titleController.text = post.title;
      _descriptionController.text = post.description;
      expirationDate = post.expirationDate;

      // keep the existing image data available for edit mode preview
      _image = XFile(post.imageBase64);

      // prefill the saved pickup location
      _location = LocationResult(
        name: post.pickupLocationName,
        latitude: post.latitude,
        longitude: post.longitude,
      );

      // restore selected tags after the tags provider is available
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final tagsProvider = context.read<TagsProvider>();

        setState(() {
          dietaryTags = post.tags
              .where((tag) => tagsProvider.dietaryOptions.contains(tag))
              .toList();

          interestTags = post.tags
              .where((tag) => tagsProvider.interestOptions.contains(tag))
              .toList();
        });
      });
    }
  }

  // capture and crop the pantry item photo
  Future<void> pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 25,
    );

    if (picked == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.black,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
        ),
        IOSUiSettings(title: 'Crop Image', aspectRatioLockEnabled: true),
      ],
    );

    if (cropped == null) return;

    setState(() {
      _image = XFile(cropped.path);
    });
  }

  // choose the pantry item expiration date
  Future<void> pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: expirationDate ?? today,
      firstDate: today,
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      expirationDate = picked;
    });
  }

  // create or update a pantry post in firestore
  Future<void> submitPost() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (_image == null ||
        title.isEmpty ||
        description.isEmpty ||
        expirationDate == null ||
        _location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Photo, title, description, expiration date, and pickup location are required.',
          ),
        ),
      );
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User information not found.')),
      );
      return;
    }

    final allTags = [...dietaryTags, ...interestTags];
    final pantry = context.read<PantryProvider>();
    final profileProvider = context.read<ProfileProvider>();

    // prefer the profile name, then firebase display name, then email fallback
    final currentName = profileProvider.name.trim().isNotEmpty
        ? profileProvider.name.trim()
        : currentUser.displayName?.trim().isNotEmpty == true
        ? currentUser.displayName!.trim()
        : currentUser.email ?? 'Community member';

    // convert the selected image to base64 before saving to firestore
    final bytes = await File(_image!.path).readAsBytes();
    final base64Image = base64Encode(bytes);

    if (isEdit) {
      final originalPost = widget.post!;

      // preserve request, reservation, and qr fields when editing post details
      await pantry.updatePost(
        PantryPost(
          id: originalPost.id,
          ownerUid: originalPost.ownerUid,
          ownerName: originalPost.ownerName,
          ownerVerified: originalPost.ownerVerified,
          title: title,
          description: description,
          tags: allTags,
          quantity: originalPost.quantity,
          imageBase64: base64Image,
          status: originalPost.status,
          requesterId: originalPost.requesterId,
          requesterName: originalPost.requesterName,
          requestedAt: originalPost.requestedAt,
          reservedByUid: originalPost.reservedByUid,
          reservedAt: originalPost.reservedAt,
          qrCodeData: originalPost.qrCodeData,
          exchangeCompleted: originalPost.exchangeCompleted,
          createdAt: originalPost.createdAt,
          expirationDate: expirationDate!,
          pickupLocationName: _location!.name,
          latitude: _location!.latitude,
          longitude: _location!.longitude,
          meetupTime: originalPost.meetupTime,
        ),
      );
    } else {
      // new pantry posts start as available and have no requester yet
      await pantry.addPost(
        PantryPost(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          ownerUid: currentUser.uid,
          ownerName: currentName,
          ownerVerified: false,
          title: title,
          description: description,
          tags: allTags,
          quantity: 1,
          imageBase64: base64Image,
          status: 'available',
          requesterId: null,
          requesterName: null,
          requestedAt: null,
          reservedByUid: null,
          reservedAt: null,
          qrCodeData: null,
          exchangeCompleted: false,
          createdAt: DateTime.now(),
          expirationDate: expirationDate!,
          pickupLocationName: _location!.name,
          latitude: _location!.latitude,
          longitude: _location!.longitude,
          meetupTime: null,
        ),
      );
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Pantry Post' : 'Create Pantry Post'),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _image == null
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, size: 40),
                                SizedBox(height: 8),
                                Text('Take Photo'),
                              ],
                            ),
                          )
                        : Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: isEdit
                                    ? Image.memory(
                                        base64Decode(widget.post!.imageBase64),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      )
                                    : Image.file(
                                        File(_image!.path),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(
                                      Icons.crop,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Title',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              TextField(
                controller: _titleController,
                maxLength: 50,
                decoration: InputDecoration(
                  hintText: 'What are you sharing? e.g. eggs',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  counterText: '',
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _titleController,
                  builder: (context, value, _) {
                    final length = value.text.length;

                    return AnimatedOpacity(
                      opacity: length > 0 ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        '$length / 50',
                        style: TextStyle(
                          fontSize: 12,
                          color: length > 40 ? Colors.orange : Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _descriptionController,
                        maxLength: maxDescriptionLength,
                        minLines: 3,
                        maxLines: 6,
                        keyboardType: TextInputType.multiline,
                        scrollPhysics: const BouncingScrollPhysics(),
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: 'Tell us a little about this item...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          counterText: '',
                        ),
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _descriptionController,
                          builder: (context, value, _) {
                            final length = value.text.length;
                            final isNearLimit =
                                length > maxDescriptionLength * 0.8;

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isNearLimit
                                    ? Colors.orange.withValues(alpha: 0.1)
                                    : Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$length / $maxDescriptionLength',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isNearLimit
                                      ? Colors.orange
                                      : Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Expiration Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              GestureDetector(
                onTap: pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        expirationDate == null
                            ? 'Select date'
                            : DateFormat('MMM d, yyyy').format(expirationDate!),
                      ),
                      const Icon(Icons.calendar_today, size: 18),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),

              TagsSection(
                dietaryTags: dietaryTags,
                interestTags: interestTags,
                onDietaryChanged: (tags) {
                  setState(() => dietaryTags = tags);
                },
                onInterestChanged: (tags) {
                  setState(() => interestTags = tags);
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Pickup Location',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              GestureDetector(
                onTap: () async {
                  // open map picker and save the selected location result
                  final result = await LocationPickerModal.show(
                    context,
                    initial: _location,
                  );

                  if (result == null) return;

                  setState(() => _location = result);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _location == null
                          ? Colors.grey.shade400
                          : colorScheme.primary,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: _location == null
                            ? Colors.grey
                            : colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _location?.name ?? 'Set pickup location',
                          style: TextStyle(
                            color: _location == null ? Colors.grey : null,
                            fontWeight: _location != null
                                ? FontWeight.w500
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitPost,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    isEdit ? 'Update Item' : 'Post Item',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
