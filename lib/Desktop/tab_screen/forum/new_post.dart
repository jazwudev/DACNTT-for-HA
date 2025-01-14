import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
        const SnackBar(
            content: Text('Please enter some content or add images')),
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
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.5,
                height: MediaQuery.of(context).size.height * 0.4,
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.close,
                                      color: Colors.black54),
                                ),
                                const Text(
                                  'New Post',
                                  style: TextStyle(
                                    fontSize: 16,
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
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1c49ff),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(
                      thickness: 1,
                    ),

                    // Main Content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar Column
                              Column(
                                children: [
                                  FutureBuilder<Map<String, dynamic>>(
                                    future: widget.userInfo,
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const CircularProgressIndicator();
                                      }

                                      final userData = snapshot.data ?? {};
                                      return CircleAvatar(
                                        radius: 20,
                                        backgroundImage: userData["photoUrl"] !=
                                                null
                                            ? NetworkImage(userData["photoUrl"])
                                            : const AssetImage(
                                                    'assets/images/profile.png')
                                                as ImageProvider,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FutureBuilder<Map<String, dynamic>>(
                                      future: widget.userInfo,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const CircularProgressIndicator();
                                        }

                                        final userData = snapshot.data ?? {};
                                        return Text(
                                          userData['displayName'] ?? 'Guest',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black54,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    // Post Content
                                    TextField(
                                      cursorColor: const Color(0xFF1c49ff),
                                      controller: _postController,
                                      maxLines: null,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: "What's new?",
                                        hintStyle: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                        border: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Hashtags
                                    TextField(
                                      cursorColor: const Color(0xFF1c49ff),
                                      controller: _hashtagController,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: "#hashtags",
                                        hintStyle: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                        border: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Image Preview Grid
                                    if (_images.isNotEmpty)
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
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
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  image: DecorationImage(
                                                    image: kIsWeb
                                                        ? MemoryImage(
                                                                _images[index])
                                                            as ImageProvider
                                                        : FileImage(File(
                                                            _images[index]
                                                                .path)),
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
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration:
                                                        const BoxDecoration(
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
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Bottom Actions
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              await _pickImages();
                              setState(() {});
                            },
                            icon: const Icon(FontAwesomeIcons.images,
                                color: Colors.grey),
                          ),
                          const Text(
                            'Add Photos',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () {
                              _uploadPost();
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF1c49ff),
                                width: 1.0,
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Post',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF1c49ff),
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
