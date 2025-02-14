import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Desktop/tab_screen/forum/CreateGroupModal.dart';

class CreateGroupButton extends StatelessWidget {
  final String? userId;

  const CreateGroupButton({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User ID not found')),
          );
          return;
        }

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) {
            return FractionallySizedBox(
              heightFactor: 0.9,
              child: CreateGroupModal(
                creatorUserId: userId!,
                onCreateGroup: (String name, List<String> members) async {
                  try {
                    final response = await ChatService().createGroup(
                      name: name,
                      createdBy: userId!,
                      members: members,
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Group created successfully: ${response['message']}'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to create group: $e')),
                      );
                    }
                  }
                },
              ),
            );
          },
        );
      },
      icon: const Icon(
        FontAwesomeIcons.plus,
        color: Colors.black54,
      ),
    );
  }
}
