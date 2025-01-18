import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/User/modals/UserController.dart';
import 'package:my_project/Admin/tab_admin/User/modals/user_dialogs.dart';
import 'package:my_project/Admin/tab_admin/User/models/UserModel.dart';
import 'package:my_project/Admin/tab_admin/User/widgets/user_widgets.dart';

class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  final UserController _userController = UserController();
  late Future<List<UserModel>> _usersFuture;
  String _selectedRole = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = ''; 

  @override
  void initState() {
    super.initState();
    _refreshUsers();
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _usersFuture = _userController.fetchUsers();
    });
  }

  Future<void> _handleDeleteUser(String id) async {
    await _userController.deleteUser(context, id);
    _refreshUsers();
  }

  Future<void> _handleCreateUser(Map<String, dynamic> userData) async {
    await _userController.createUser(userData);
    _refreshUsers();
  }

  Future<void> _handleUpdateUser(String id, Map<String, dynamic> userData) async {
    await _userController.updateUser(id, userData);
    _refreshUsers();
  }

  List<UserModel> _filterUsers(List<UserModel> users) {
    return users.where((user) {
      final matchesRole = _selectedRole == 'All' || user.role == _selectedRole;
      final matchesSearch = user.displayName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesRole && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            UserWidgets.buildHeader(
              _searchController,
              _selectedRole,
              (newValue) {
                setState(() {
                  _selectedRole = newValue!;
                });
              },
              (query) {
                setState(() {
                  _searchQuery = query; // Cập nhật từ khóa tìm kiếm
                });
              },
            ),
            Expanded(
              child: FutureBuilder<List<UserModel>>(
                future: _usersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Error: ${snapshot.error}'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _refreshUsers,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('Không có người dùng nào.'));
                  } else {
                    final users = _filterUsers(snapshot.data!);
                    return UserWidgets.buildDataTable(
                      users,
                      _selectedRole,
                      context,
                      _handleDeleteUser,
                      (user) => UserDialogs.showEditUserDialog(
                        context,
                        user,
                        _userController,
                        _handleUpdateUser,
                      ),
                      (id) => _userController.toggleUserStatus(id),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          UserDialogs.showAddUserDialog(context, _userController, _handleCreateUser);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}