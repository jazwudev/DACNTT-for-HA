import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/UserModel.dart';

class UserWidgets {
  static Widget buildHeader(
    TextEditingController searchController,
    String selectedRole,
    Function(String?) onRoleChanged,
    Function(String) onSearchChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Color(0xfff5f5f5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 200,
                child: TextField(
                  autofillHints: null,
                  controller: searchController,
                  cursorColor: Color(0xFF1c49ff),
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
                  onChanged: onSearchChanged,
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
                  value: selectedRole,
                  onChanged: onRoleChanged,
                  items: <String>['All', 'user', 'admin']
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

  static Widget buildDataTable(
      List<UserModel> users,
      String selectedRole,
      BuildContext context,
      Function(String) onDelete,
      Function(UserModel) onEdit,
      Function(String) onToggleStatus) {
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
              .where(
                  (user) => selectedRole == 'All' || user.role == selectedRole)
              .map((user) => _buildUserRow(
                  user, context, onDelete, onEdit, onToggleStatus))
              .toList(),
        ),
      ),
    );
  }

  static DataRow _buildUserRow(
      UserModel user,
      BuildContext context,
      Function(String) onDelete,
      Function(UserModel) onEdit,
      Function(String) onToggleStatus) {
    return DataRow(
      cells: [
        DataCell(
          CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage(user.photoUrl),
            onBackgroundImageError: (_, __) {

            },
            child: Icon(Icons.person, size: 16),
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
                  onEdit(user);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 12),
                onPressed: () {
                  onDelete(user.uid);
                },
              ),
              IconButton(
                icon: Icon(
                  user.isVerified ? Icons.lock : Icons.lock_open,
                  size: 12,
                ),
                onPressed: () {
                  onToggleStatus(user.uid);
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

  static String _formatTimestamp(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${date.day}/${date.month}/${date.year}';
  }
}
