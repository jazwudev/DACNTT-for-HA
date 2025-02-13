import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/Notifications/widgets/NotificationContent.dart';
import 'package:zap/Admin/tab_admin/Notifications/widgets/TemplateSection.dart';
import 'package:zap/Admin/tab_admin/User/modals/UserController.dart';
import 'package:zap/Admin/tab_admin/models/NotificationTemplate.dart';
import 'package:zap/Admin/tab_admin/models/UserModel.dart';
import 'package:zap/Api/AdminService.dart';

class NotificationTab extends StatefulWidget {
  const NotificationTab({super.key});

  @override
  State<NotificationTab> createState() => _NotificationTabState();
}

class _NotificationTabState extends State<NotificationTab> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final UserController _userController = UserController();
  final ScrollController _scrollController = ScrollController();

  bool _isSending = false;
  bool _isSendToAll = true;
  bool _isScheduled = false;
  DateTime? _scheduledDateTime;

  final List<UserModel> _selectedUsers = [];
  late Future<List<UserModel>> _users;
  List<UserModel> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    AdminService.initialize();
    _loadUsers();
    _startPeriodicRefresh();
    _setupSearchListener();
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      setState(() {
        _filterUsers();
      });
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startPeriodicRefresh() {
    Future.delayed(const Duration(minutes: 5), () {
      if (mounted) {
        _loadUsers();
        _startPeriodicRefresh();
      }
    });
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _userController.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = Future.value(users);
        _filterUsers();
      });
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar("Không thể tải danh sách người dùng: $e");
    }
  }

  void _filterUsers() {
    if (!mounted) return;

    final searchTerm = _searchController.text.toLowerCase();
    _users.then((users) {
      setState(() {
        _filteredUsers = users.where((user) {
          return user.displayName.toLowerCase().contains(searchTerm) ||
              user.email.toLowerCase().contains(searchTerm);
        }).toList();
      });
    });
  }

  Future<void> _handleSendNotification() async {
    if (!_validateNotification()) return;

    setState(() => _isSending = true);

    try {
      final userIds =
          _isSendToAll ? null : _selectedUsers.map((u) => u.uid).toList();
      final success = await AdminService().sendNotification(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        userIds: userIds,
        scheduledTime: _isScheduled ? _scheduledDateTime : null,
      );

      if (!mounted) {
        return;
      }

      if (success) {
        _showSuccessSnackBar(_getSuccessMessage());
        _clearForm();
      } else {
        _showErrorSnackBar("Gửi thông báo thất bại");
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar("Lỗi khi gửi thông báo: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  bool _validateNotification() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      _showErrorSnackBar("Vui lòng nhập tiêu đề và nội dung");
      return false;
    }

    if (!_isSendToAll && _selectedUsers.isEmpty) {
      _showErrorSnackBar("Vui lòng chọn ít nhất một người nhận");
      return false;
    }

    if (_isScheduled) {
      if (_scheduledDateTime == null) {
        _showErrorSnackBar("Vui lòng chọn thời gian gửi");
        return false;
      }

      if (_scheduledDateTime!.isBefore(DateTime.now())) {
        _showErrorSnackBar("Thời gian đã chọn không hợp lệ");
        return false;
      }
    }

    return true;
  }

  String _getSuccessMessage() {
    return _isScheduled
        ? "Đã lên lịch gửi thông báo thành công!"
        : "Gửi thông báo thành công!";
  }

  void _loadTemplate(NotificationTemplate template) {
    setState(() {
      _titleController.text = template.title;
      _bodyController.text = template.body;
    });
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _clearForm() {
    _titleController.clear();
    _bodyController.clear();
    setState(() {
      _selectedUsers.clear();
      _isSendToAll = true;
      _isScheduled = false;
      _scheduledDateTime = null;
    });
  }

  Future<void> _showSchedulePicker() async {
    final currentDate = DateTime.now();

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: _scheduledDateTime ?? currentDate,
      firstDate: currentDate,
      lastDate: currentDate.add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      final TimeOfDay? selectedTime = mounted
          ? await showTimePicker(
              context: context,
              initialTime:
                  TimeOfDay.fromDateTime(_scheduledDateTime ?? currentDate),
              builder: (builderContext, child) {
                return Theme(
                  data: Theme.of(builderContext).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: Theme.of(builderContext).primaryColor,
                    ),
                  ),
                  child: child!,
                );
              },
            )
          : null;

      if (!context.mounted) return;

      if (selectedTime != null) {
        setState(() {
          _scheduledDateTime = DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
            selectedTime.hour,
            selectedTime.minute,
          );
        });
      }
    }
  }

  Widget _buildReceiverSection() {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Người nhận",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                if (!_isSendToAll)
                  Badge(
                    label: Text("${_selectedUsers.length}"),
                    child: const Icon(Icons.people),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildReceiverOption(
                    title: "Tất cả người dùng",
                    value: true,
                    icon: Icons.people_alt,
                  ),
                ),
                Expanded(
                  child: _buildReceiverOption(
                    title: "Chọn người nhận",
                    value: false,
                    icon: Icons.person_add,
                  ),
                ),
              ],
            ),
            if (!_isSendToAll) _buildUserSelection(),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiverOption({
    required String title,
    required bool value,
    required IconData icon,
  }) {
    return RadioListTile<bool>(
      title: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 12))),
        ],
      ),
      value: value,
      groupValue: _isSendToAll,
      onChanged: (newValue) {
        setState(() {
          _isSendToAll = newValue!;
          if (_isSendToAll) _selectedUsers.clear();
        });
      },
      dense: true,
    );
  }

  Widget _buildUserSelection() {
    return Column(
      children: [
        const SizedBox(height: 8),
        TextField(
          autofillHints: null,
          controller: _searchController,
          decoration: InputDecoration(
            labelText: "Tìm kiếm người dùng",
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _filterUsers();
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          child: Card(
            color: Colors.white,
            child: _buildUserList(),
          ),
        ),
        if (_selectedUsers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  _selectedUsers.map((user) => _buildUserChip(user)).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildUserList() {
    return FutureBuilder<List<UserModel>>(
      future: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text("Lỗi: ${snapshot.error}"),
          );
        }

        if (_filteredUsers.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text("Không tìm thấy người dùng"),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          itemCount: _filteredUsers.length,
          itemBuilder: (context, index) {
            final user = _filteredUsers[index];
            return CheckboxListTile(
              title: Text(user.displayName),
              subtitle: Text(user.email),
              value: _selectedUsers.contains(user),
              onChanged: (selected) {
                setState(() {
                  if (selected!) {
                    _selectedUsers.add(user);
                  } else {
                    _selectedUsers.remove(user);
                  }
                });
              },
              dense: true,
            );
          },
        );
      },
    );
  }

  Widget _buildUserChip(UserModel user) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor,
        child: Text(
          user.displayName[0].toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ),
      label: Text(user.displayName),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: () {
        setState(() {
          _selectedUsers.remove(user);
        });
      },
    );
  }

  Widget _buildScheduleSection() {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule),
                const SizedBox(width: 8),
                const Text(
                  "Hẹn giờ gửi",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Switch.adaptive(
                  value: _isScheduled,
                  onChanged: (value) {
                    setState(() {
                      _isScheduled = value;
                      if (!value) _scheduledDateTime = null;
                    });
                  },
                ),
              ],
            ),
            if (_isScheduled) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _showSchedulePicker,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _scheduledDateTime != null
                      ? 'Đã chọn: ${_formatDateTime(_scheduledDateTime!)}'
                      : 'Chọn thời gian',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              if (_scheduledDateTime != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Thông báo sẽ được gửi vào ${_formatDateTime(_scheduledDateTime!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildPreviewSection() {
    if (_titleController.text.isEmpty && _bodyController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.preview),
                SizedBox(width: 8),
                Text(
                  "Xem trước thông báo",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _titleController.text,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        "Bây giờ",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  if (_bodyController.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(_bodyController.text),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _isSending ? null : _handleSendNotification,
        icon: _isSending
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                _isScheduled ? Icons.schedule_send : Icons.send,
                color: Colors.white,
              ),
        label: Text(
          _isSending
              ? "Đang xử lý..."
              : _isScheduled
                  ? "Lên lịch gửi thông báo"
                  : "Gửi thông báo ngay",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isScheduled ? Colors.orange : Color(0xFF1c49ff),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
          shadowColor: Color.fromARGB(77, 0, 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff5f5f5),
      appBar: AppBar(
        backgroundColor: Color(0xfff5f5f5),
        title: const Text("Gửi thông báo"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Làm mới danh sách',
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Templatesection(loadTemplate: _loadTemplate),
              const SizedBox(height: 16),
              _buildReceiverSection(),
              const SizedBox(height: 16),
              Notificationcontent(
                titleController: _titleController,
                bodyController: _bodyController,
              ),
              const SizedBox(height: 16),
              _buildScheduleSection(),
              const SizedBox(height: 16),
              _buildPreviewSection(),
              const SizedBox(height: 24),
              _buildSendButton(),
            ],
          ),
        ),
      ),
    );
  }
}
