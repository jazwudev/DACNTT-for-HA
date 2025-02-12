import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';

class CreateGroupModal extends StatefulWidget {
  final Function(String name, List<String> members) onCreateGroup;
  final String creatorUserId;

  const CreateGroupModal({
    super.key,
    required this.onCreateGroup,
    required this.creatorUserId,
  });

  @override
  State<CreateGroupModal> createState() => _CreateGroupModalState();
}

class _CreateGroupModalState extends State<CreateGroupModal> {
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  final List<String> _selectedMembers = [];

  final UserService _userService = UserService();

  @override
  void dispose() {
    _searchController.dispose();
    _groupNameController.dispose();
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

  void _toggleMemberSelection(String uid) {
    setState(() {
      if (_selectedMembers.contains(uid)) {
        _selectedMembers.remove(uid);
      } else {
        _selectedMembers.add(uid);
      }
    });
  }

  void _createGroup() {
    final groupName = _groupNameController.text.trim();
    if (groupName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a group name')),
      );
      return;
    }

    if (_selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one member')),
      );
      return;
    }

    // Thêm userId của người tạo vào danh sách thành viên
    if (!_selectedMembers.contains(widget.creatorUserId)) {
      _selectedMembers.add(widget.creatorUserId);
    }

    // Gọi hàm onCreateGroup với danh sách thành viên đã cập nhật
    widget.onCreateGroup(groupName, _selectedMembers);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      height: MediaQuery.of(context).size.height * 0.9,
      width: MediaQuery.of(context).size.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
  autofillHints: null,
            controller: _groupNameController,
            decoration: const InputDecoration(
              labelText: 'Group Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
  autofillHints: null,
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Members',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _searchUsers(_searchController.text),
              ),
            ),
            onChanged: _searchUsers,
          ),
          const SizedBox(height: 16),
          _isLoading
              ? const CircularProgressIndicator()
              : Expanded(
                  child: ListView.builder(
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(user['photoUrl']),
                        ),
                        title: Text(user['displayName']),
                        subtitle: Text(user['email']),
                        trailing: Checkbox(
                          value: _selectedMembers.contains(user['uid']),
                          onChanged: (value) =>
                              _toggleMemberSelection(user['uid']),
                        ),
                      );
                    },
                  ),
                ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _createGroup,
            child: const Text('Create Group'),
          ),
        ],
      ),
    );
  }
}
