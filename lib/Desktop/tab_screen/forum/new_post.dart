import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_project/Api/ForumService.dart';
import 'dart:io';

class NewPostButton extends StatefulWidget {
  final Future<Map<String, dynamic>> userInfo;
  const NewPostButton({super.key, required this.userInfo});

  @override
  State<NewPostButton> createState() => _NewPostButtonState();
}

class _NewPostButtonState extends State<NewPostButton> {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _hashtagController = TextEditingController();
  dynamic _image;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      if (kIsWeb) {
        final XFile? image =
            await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          final bytes = await image.readAsBytes();
          setState(() {
            _image = bytes;
          });
        }
      } else {
        final XFile? image =
            await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          setState(() {
            _image = File(image.path);
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi chọn ảnh: $e')),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _image = null;
    });
  }

  Future<void> _uploadPost() async {
    final content = _postController.text.trim();
    final hashtags = _hashtagController.text.trim();

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some content')),
      );
      return;
    }

    try {
      final newPost = await ForumService.uploadPost(
        content: content,
        hashtags: hashtags,
        post: _image,
      );

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post uploaded successfully')),
      );

      // Reset các trường nhập liệu
      _postController.clear();
      _hashtagController.clear();
      setState(() {
        _image = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload post: $e')),
      );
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
          color: Colors.black, // Màu viền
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
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.white,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.4,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFe5e5e5),
                          width: 1.0,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const Text(
                            'New Post',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const Icon(
                            Iconsax.more_circle,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FutureBuilder<Map<String, dynamic>>(
                            future: widget.userInfo,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              } else if (snapshot.hasError) {
                                return const Icon(Icons.error);
                              } else if (!snapshot.hasData ||
                                  snapshot.data!.isEmpty) {
                                return Column(
                                  children: [
                                    CircleAvatar(
                                      // ignore: deprecated_member_use
                                      backgroundColor:
                                          Colors.blue.withOpacity(0.1),
                                      radius: 50,
                                      child: Image.asset(
                                        'assets/images/profile.png',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Guest',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                );
                              } else {
                                final userData = snapshot.data!;
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      // ignore: deprecated_member_use
                                      backgroundColor:
                                          Colors.blue.withOpacity(0.1),
                                      radius: 20,
                                      backgroundImage: userData["photoUrl"] !=
                                              null
                                          ? NetworkImage(userData["photoUrl"])
                                          : const AssetImage(
                                                  'assets/images/profile.png')
                                              as ImageProvider,
                                      child: userData["photoUrl"] == null
                                          ? Image.asset(
                                              'assets/images/profile.png',
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            userData['displayName'] ?? 'Guest',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          TextField(
                                            controller: _postController,
                                            cursorColor:
                                                const Color(0xFF1c49ff),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                            ),
                                            decoration: const InputDecoration(
                                              labelText: "What's new",
                                              labelStyle: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                          ),
                                          TextField(
                                            controller: _hashtagController,
                                            cursorColor:
                                                const Color(0xFF1c49ff),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                            ),
                                            decoration: const InputDecoration(
                                              labelText:
                                                  "Hashtags (comma separated)",
                                              labelStyle: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                          ),
                                          _image != null
                                              ? Stack(
                                                  children: [
                                                    Image.file(
                                                      _image!,
                                                      width: 100,
                                                      height: 100,
                                                      fit: BoxFit.cover,
                                                    ),
                                                    Positioned(
                                                      top: 0,
                                                      right: 0,
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons.close,
                                                          color: Colors.red,
                                                        ),
                                                        onPressed: _removeImage,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : IconButton(
                                                  onPressed: _pickImage,
                                                  icon: const Icon(
                                                    EvaIcons.imageOutline,
                                                    size: 16,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(
                          width: 20,
                          child: VerticalDivider(
                            color: Colors.black,
                            thickness: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Profiles that you follow can reply and quote',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            _uploadPost();
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: const Text(
                            'Post',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
