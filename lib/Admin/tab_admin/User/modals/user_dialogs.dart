import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/User/modals/UserController.dart';
import 'package:zap/Admin/tab_admin/models/UserModel.dart';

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
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    emailController.text.isEmpty ||
                    roleController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Vui lòng điền đầy đủ thông tin')),
                  );
                  return;
                }

                final userData = {
                  'displayName': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'role': roleController.text.trim(),
                };

                onCreateUser(userData);
                if (context.mounted) Navigator.of(context).pop();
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
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    emailController.text.isEmpty ||
                    roleController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Vui lòng điền đầy đủ thông tin')),
                  );
                  return;
                }

                final userData = {
                  'displayName': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'role': roleController.text.trim(),
                };

                onUpdateUser(user.uid, userData);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Cập nhật'),
            ),
          ],
        );
      },
    );
  }
}
