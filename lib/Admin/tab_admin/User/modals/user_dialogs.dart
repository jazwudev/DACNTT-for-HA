import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/User/modals/UserController.dart';
import 'package:my_project/Admin/tab_admin/models/UserModel.dart';

class UserDialogs {
  static void showAddUserDialog(
    BuildContext context,
    UserController userController,
    Function(Map<String, dynamic>) onCreateUser,
  ) {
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
  autofillHints: null,
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
  autofillHints: null,
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
  autofillHints: null,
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
                onCreateUser(userData); // Gọi callback để tạo người dùng
                Navigator.of(context).pop();
              },
              child: const Text('Thêm'),
            ),
          ],
        );
      },
    );
  }

  static void showEditUserDialog(
    BuildContext context,
    UserModel user,
    UserController userController,
    Function(String, Map<String, dynamic>) onUpdateUser,
  ) {
    final TextEditingController nameController = TextEditingController(text: user.displayName);
    final TextEditingController emailController = TextEditingController(text: user.email);
    final TextEditingController roleController = TextEditingController(text: user.role);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cập nhật thông tin người dùng'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
  autofillHints: null,
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
  autofillHints: null,
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
  autofillHints: null,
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
                onUpdateUser(user.uid, userData);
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