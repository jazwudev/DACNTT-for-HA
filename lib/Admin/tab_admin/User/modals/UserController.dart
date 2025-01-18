import 'package:flutter/material.dart';
import 'package:my_project/api/AdminService.dart';
import 'package:my_project/Admin/tab_admin/User/models/UserModel.dart';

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
    bool confirmDelete = await showDialog(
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
    );

    if (confirmDelete == true) {
      try {
        await _adminService.deleteUser(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Người dùng đã được xóa thành công')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete user: $e')),
        );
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