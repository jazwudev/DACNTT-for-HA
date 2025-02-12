import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/UserModel.dart';
import 'package:my_project/Api/AdminService.dart';

class UserController {
  final AdminService _adminService = AdminService();

  Future<List<UserModel>> fetchUsers() async {
    try {
      return await _adminService.listUsers();
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  Future<void> deleteUser(BuildContext context, String id) async {
    bool confirmDelete = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Xác nhận xóa'),
              content: const Text('Bạn có chắc chắn muốn xóa người dùng này không?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Hủy'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Đồng ý'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (confirmDelete) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return const AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Đang xóa..."),
                ],
              ),
            );
          },
        );

        await _adminService.deleteUser(id);

        if (context.mounted) Navigator.of(context).pop();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Người dùng đã được xóa thành công')),
          );
        }
      } catch (e) {
        if (context.mounted) Navigator.of(context).pop();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi khi xóa người dùng: $e')),
          );
        }
      }
    }
  }


  Future<void> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      await _adminService.updateUser(id, userData);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> toggleUserStatus(String id) async {
    try {
      await _adminService.toggleUserStatus(id);
    } catch (e) {
      throw Exception('Failed to toggle user status: $e');
    }
  }

  Future<void> createUser(Map<String, dynamic> userData) async {
    try {
      await _adminService.createUser(userData);
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }
}