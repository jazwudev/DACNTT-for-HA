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

  Future<void> deleteUser(String id) async {
    try {
      await _adminService.deleteUser(id);
    } catch (e) {
      throw Exception('Failed to delete user: $e');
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
