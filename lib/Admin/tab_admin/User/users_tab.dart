import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/User/models/UserModel.dart';
import 'package:my_project/api/AdminService.dart';

class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  final AdminService _adminService = AdminService();
  late Future<List<UserModel>> _usersFuture;
  String _selectedRole = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    AdminService.initialize();
    _usersFuture = _fetchUsers();
  }

  Future<List<UserModel>> _fetchUsers() async {
    try {
      return await _adminService.listUsers();
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _usersFuture = _fetchUsers();
    });
  }

  Future<void> _deleteUser(String id) async {
    try {
      await _adminService.deleteUser(id);
      _refreshUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete user: $e')),
      );
    }
  }

  Future<void> _updateUser(String id, Map<String, dynamic> userData) async {
    try {
      await _adminService.updateUser(id, userData);
      _refreshUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update user: $e')),
      );
    }
  }

  Future<void> _toggleUserStatus(String id) async {
    try {
      await _adminService.toggleUserStatus(id);
      _refreshUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle user status: $e')),
      );
    }
  }

  Future<void> _updateUserRole(String id, String role) async {
    try {
      await _adminService.updateUserRole(id, role);
      _refreshUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update user role: $e')),
      );
    }
  }

  Future<void> _createUser(Map<String, dynamic> userData) async {
    try {
      await _adminService.createUser(userData);
      _refreshUsers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create user: $e')),
      );
    }
  }

  String _formatTimestamp(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHeader(),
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
                    final users = snapshot.data!;
                    return _buildDataTable(users);
                  }
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddUserDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController roleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thêm người dùng mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(labelText: 'Vai trò'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                final userData = {
                  'displayName': nameController.text,
                  'email': emailController.text,
                  'role': roleController.text,
                };
                _createUser(userData);
                Navigator.of(context).pop();
              },
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xfff5f5f5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 200,
                child: TextField(
                  controller: _searchController,
                  cursorColor: const Color(0xFF1c49ff),
                  decoration: InputDecoration(
                    labelText: 'Searching...',
                    labelStyle:
                        const TextStyle(color: Color(0xff828282), fontSize: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade500,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 12,
                    ),
                    isDense: true,
                    hintStyle:
                        const TextStyle(fontSize: 10, color: Color(0xff828282)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedRole,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedRole = newValue!;
                    });
                  },
                  items: <String>['All', 'User', 'Admin']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }).toList(),
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, size: 16),
                  isDense: true,
                  dropdownColor: Colors.white,
                ),
              ),
            ],
          ),
          const Row(
            children: [
              Text(
                'Pages',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 10, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                'Users',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(List<UserModel> users) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          columns: const [
            DataColumn(
                label: Text('Ảnh',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Họ và tên',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Email',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Trạng thái',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Ngày tạo',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Vai trò',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
            DataColumn(
                label: Text('Hành động',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ))),
          ],
          rows: users
              .where((user) => _selectedRole == 'All' || user.role == _selectedRole)
              .map((user) => _buildUserRow(user))
              .toList(),
        ),
      ),
    );
  }

  DataRow _buildUserRow(UserModel user) {
    return DataRow(
      cells: [
        DataCell(
          CircleAvatar(
            backgroundImage: NetworkImage(user.photoUrl),
            radius: 16,
          ),
        ),
        DataCell(Text(user.displayName, style: const TextStyle(fontSize: 10))),
        DataCell(Text(user.email, style: const TextStyle(fontSize: 10))),
        DataCell(
          Text(
            user.isVerified ? 'Đang hoạt động' : 'Chờ xác nhận',
            style: TextStyle(
              fontSize: 10,
              color: user.isVerified ? Colors.green : Colors.orange,
            ),
          ),
        ),
        DataCell(Text(_formatTimestamp(user.createdAt),
            style: const TextStyle(fontSize: 10))),
        DataCell(Text(user.role, style: const TextStyle(fontSize: 10))),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 12),
                onPressed: () {
                  _showEditUserDialog(context, user);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 12),
                onPressed: () {
                  _deleteUser(user.uid);
                },
              ),
              IconButton(
                icon: Icon(
                  user.isVerified ? Icons.lock : Icons.lock_open,
                  size: 12,
                ),
                onPressed: () {
                  _toggleUserStatus(user.uid);
                },
              ),
              IconButton(
                icon: const Icon(Icons.visibility, size: 12),
                onPressed: () {
                  // Xem báo cáo tiến độ cá nhân
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    final TextEditingController nameController =
        TextEditingController(text: user.displayName);
    final TextEditingController emailController =
        TextEditingController(text: user.email);
    final TextEditingController roleController =
        TextEditingController(text: user.role);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cập nhật thông tin người dùng'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: roleController,
                decoration: const InputDecoration(labelText: 'Vai trò'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                final userData = {
                  'displayName': nameController.text,
                  'email': emailController.text,
                  'role': roleController.text,
                };
                _updateUser(user.uid, userData);
                Navigator.of(context).pop();
              },
              child: const Text('Cập nhật'),
            ),
          ],
        );
      },
    );
  }
}