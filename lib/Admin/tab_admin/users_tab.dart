import 'package:flutter/material.dart';

class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  final List<Map<String, dynamic>> users = [
    {
      'name': 'Đoàn Văn Đức',
      'email': 'ginsengab@gmail.com',
      'status': 'Đang hoạt động',
      'learningHistory': 'Đã hoàn thành 5 khóa học',
      'role': 'User',
    },
    {
      'name': 'Đoàn Minh Nhật',
      'email': 'blackkey21@gmail.com',
      'status': 'Đang hoạt động',
      'learningHistory': 'Đang học khóa Flutter',
      'role': 'Admin',
    },
    {
      'name': 'Vũ Ngọc Minh',
      'email': 'thanhxuan222@gmail.com',
      'status': 'Đang hoạt động',
      'learningHistory': 'Chưa tham gia khóa học nào',
      'role': 'User',
    },
    {
      'name': 'Phạm Trung Khang',
      'email': 'condanh222@gmail.com',
      'status': 'Chờ xác nhận',
      'learningHistory': 'Đã hoàn thành 2 khóa học',
      'role': 'Admin',
    },
  ];

  String _selectedRole = 'All';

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
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.shade300,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DataTable(
                      columns: const [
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
                            label: Text('Lịch sử học tập',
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
                          .where((user) =>
                              _selectedRole == 'All' ||
                              user['role'] == _selectedRole)
                          .map(
                            (user) => DataRow(
                              cells: [
                                DataCell(Text(user['name'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(user['email'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(
                                  Text(
                                    user['status'],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: user['status'] == 'Đang hoạt động'
                                          ? Colors.green
                                          : Colors.orange,
                                    ),
                                  ),
                                ),
                                DataCell(Text(user['learningHistory'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(Text(user['role'],
                                    style: const TextStyle(fontSize: 10))),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 12),
                                        onPressed: () {
                                          // Chỉnh sửa người dùng
                                        },
                                      ),
                                      IconButton(
                                        icon:
                                            const Icon(Icons.delete, size: 12),
                                        onPressed: () {
                                          // Xóa người dùng
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          user['status'] == 'Đang hoạt động'
                                              ? Icons.lock
                                              : Icons.lock_open,
                                          size: 12,
                                        ),
                                        onPressed: () {
                                          // Khóa/mở tài khoản
                                          _toggleUserStatus(
                                              users.indexOf(user));
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.visibility,
                                            size: 12),
                                        onPressed: () {
                                          // Xem báo cáo tiến độ cá nhân
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleUserStatus(int index) {
    setState(() {
      users[index]['status'] = users[index]['status'] == 'Đang hoạt động'
          ? 'Chờ xác nhận'
          : 'Đang hoạt động';
    });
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
              // Dropdown với nền màu trắng
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white, // Nền màu trắng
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
                  underline: const SizedBox(), // Loại bỏ gạch chân mặc định
                  icon: const Icon(Icons.arrow_drop_down, size: 16),
                  isDense: true,
                  dropdownColor:
                      Colors.white, // Nền màu trắng cho dropdown menu
                ),
              ),
            ],
          ),
          Row(
            children: const [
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
}
