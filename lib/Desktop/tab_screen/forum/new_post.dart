import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_project/Api/ForumService.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class NewPostButton extends StatefulWidget {
  final Future<Map<String, dynamic>> userInfo;
  final VoidCallback onPostUploaded;

  const NewPostButton({
    super.key,
    required this.userInfo,
    required this.onPostUploaded,
  });

  @override
  State<NewPostButton> createState() => _NewPostButtonState();
}

class _NewPostButtonState extends State<NewPostButton> {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _hashtagController = TextEditingController();
  final List<dynamic> _images = [];

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    try {
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: true,
          withData: true,
        );

        if (result != null) {
          setState(() {
            _images.addAll(result.files.map((file) => file.bytes!).toList());
          });
        }
      } else {
        final List<XFile> images = await picker.pickMultiImage();
        if (images != null) {
          setState(() {
            _images.addAll(images.map((image) => File(image.path)).toList());
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking images: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi chọn ảnh: $e')),
        );
      }
    }
  }

  void _resetState() {
    setState(() {
      _images.clear();
      _postController.clear();
      _hashtagController.clear();
    });
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> _uploadPost() async {
    final content = _postController.text.trim();
    final hashtags = _hashtagController.text.trim();

    if (content.isEmpty && _images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some content or add images')),
      );
      return;
    }

    try {
      // Upload all images and get their URLs
      List<String> imageUrls = [];
      for (var image in _images) {
        final imageUrl = await ForumService.uploadImage(image);
        imageUrls.add(imageUrl);
      }

      // Create post with all image URLs
      final newPost = await ForumService.uploadPost(
        content: content,
        hashtags: hashtags,
        images: imageUrls,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post uploaded successfully')),
        );
      }

      _resetState();
      widget.onPostUploaded();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload post: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _postController.dispose();
    _hashtagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        _showNewPostDialog(context);
      },
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        side: const BorderSide(
          color: Colors.black,
          width: 1.0,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: const Text(
        'New Post',
        style: TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
  void _showNewPostDialog(BuildContext context) {
    _resetState();
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: Colors.white,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.6,
                height: MediaQuery.of(context).size.height * 0.8,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.black54),
                        ),
                        const Text(
                          'Create New Post',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _uploadPost();
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Share',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1c49ff),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    // User Info and Content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // User Info Section
                            FutureBuilder<Map<String, dynamic>>(
                              future: widget.userInfo,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const CircularProgressIndicator();
                                }

                                final userData = snapshot.data ?? {};
                                return Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundImage: userData["photoUrl"] != null
                                          ? NetworkImage(userData["photoUrl"])
                                          : const AssetImage('assets/images/profile.png') as ImageProvider,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      userData['displayName'] ?? 'Guest',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            // Post Content
                            TextField(
                              controller: _postController,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                hintText: "What's on your mind?",
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF1c49ff)),
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Hashtags
                            TextField(
                              controller: _hashtagController,
                              decoration: const InputDecoration(
                                hintText: "#hashtags",
                                prefixIcon: Icon(Icons.tag, color: Colors.grey),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.grey),
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF1c49ff)),
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Image Preview Grid
                            if (_images.isNotEmpty)
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: _images.length,
                                itemBuilder: (context, index) {
                                  return Stack(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          image: DecorationImage(
                                            image: kIsWeb
                                                ? MemoryImage(_images[index]) as ImageProvider
                                                : FileImage(File(_images[index].path)),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: InkWell(
                                          onTap: () => setState(() {
                                            _images.removeAt(index);
                                          }),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Bottom Actions
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey, width: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              await _pickImages();
                              setState(() {});
                            },
                            icon: const Icon(Icons.photo_library, color: Colors.grey),
                          ),
                          const Text(
                            'Add Photos',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: () {
                              _uploadPost();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1c49ff),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Post',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}