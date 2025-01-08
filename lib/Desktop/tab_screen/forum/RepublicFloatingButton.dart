// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';

class RepublicFloatingButton extends StatefulWidget {
  final Future<Map<String, dynamic>> userInfo;
  const RepublicFloatingButton({super.key, required this.userInfo});

  @override
  State<RepublicFloatingButton> createState() => _RepublicFloatingButtonState();
}

class _RepublicFloatingButtonState extends State<RepublicFloatingButton> {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        _showFloatingActionDialog(context);
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(
          color: Color(0xFF1c49ff),
          width: 2.0,
        ),
      ),
      backgroundColor: Colors.white,
      child: const Icon(
        Icons.add,
        color: Color(0xFF1c49ff),
      ),
    );
  }

  void _showFloatingActionDialog(BuildContext context) {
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
                              onPressed: () {},
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              )),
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
                        FutureBuilder<Map<String, dynamic>>(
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
                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                  radius: 20,
                                  backgroundImage: userData["photoUrl"] != null
                                      ? NetworkImage(userData["photoUrl"])
                                      : const AssetImage('assets/images/profile.png') as ImageProvider,
                                  child: userData["photoUrl"] == null
                                      ? Image.asset(
                                          'assets/images/profile.png',
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      userData['displayName'] ?? 'Guest',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              EvaIcons.imageOutline,
                                              size: 16,
                                              color: Colors.black54,
                                            ),
                                            SizedBox(
                                              width: 4,
                                            ),
                                            Icon(
                                              EvaIcons.hashOutline,
                                              size: 16,
                                              color: Colors.black54,
                                            )
                                          ],
                                        ),
                                        SizedBox(
                                          width: 200,
                                          child: TextField(
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                            ),
                                            decoration: InputDecoration(
                                              labelText: "What's new",
                                              labelStyle: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            );
                            }
                          },
                        ),
                        const VerticalDivider(
                          color: Colors.black,
                          thickness: 2,
                          width: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: 8,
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
                          onPressed: () => Navigator.pop(context),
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