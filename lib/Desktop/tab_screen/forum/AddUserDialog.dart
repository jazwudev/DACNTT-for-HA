import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/Api/UserService.dart';

class AddUserDialog extends StatefulWidget {
  final Function(String) onUserSelected;

  const AddUserDialog({super.key, required this.onUserSelected});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = false;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      if (!mounted) return;
      setState(() {
        _filteredUsers = [];
      });
      return;
    }

    try {
      if (!mounted) return;
      setState(() {
        _isLoading = true;
      });

      final users = await _userService.listUsers();

      if (!mounted) return;

      final filteredUsers = users.where((user) {
        final displayName = user['displayName']?.toString().toLowerCase() ?? '';
        final email = user['email']?.toString().toLowerCase() ?? '';
        return displayName.contains(query.toLowerCase()) ||
            email.contains(query.toLowerCase());
      }).map((user) {
        return {
          'photoUrl': user['photout'] ?? user['photoUrl'] ?? '',
          'displayName': user['displayName'] ?? 'Unknown',
          'email': user['email'] ?? 'No email',
          'uid': user['uid'] ?? '',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _filteredUsers = filteredUsers;
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error searching users: $e');
      }

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to search users: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add User to Group'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search users...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: _searchUsers,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            width: 400,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? const Center(child: Text('No matching users found'))
                    : ListView.builder(
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: user['photoUrl'] != null
                                  ? NetworkImage(user['photoUrl'])
                                  : const AssetImage(
                                          'assets/default_avatar.png')
                                      as ImageProvider,
                            ),
                            title: Text(user['displayName'] ?? 'Unknown'),
                            subtitle: Text(user['email'] ?? 'No email'),
                            onTap: () {
                              if (user['uid'] != null) {
                                widget.onUserSelected(user['uid']);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('User ID is missing')),
                                );
                              }
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: const Text('Cancel'),
        ),
      ],
      insetPadding: const EdgeInsets.all(20),
    );
  }
}
