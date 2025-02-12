import 'package:flutter/material.dart';
import 'package:my_project/Api/AdminService.dart';
import 'package:uuid/uuid.dart';

/// Hàm tiện ích chung để tạo InputDecoration đồng nhất cho các TextFormField
InputDecoration commonInputDecoration(String label, {String? hintText}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
    hintText: hintText,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  );
}

class AddWritingTopicDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddTopic;

  const AddWritingTopicDialog({super.key, required this.onAddTopic});

  @override
  _AddWritingTopicDialogState createState() => _AddWritingTopicDialogState();
}

class _AddWritingTopicDialogState extends State<AddWritingTopicDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _topicController = TextEditingController();
  String? _selectedCategory;
  final Uuid _uuid = const Uuid();

  final List<String> _categories = [
    'academic_writing',
    'creative_writing',
    'personal_writing',
  ];

  @override
  void initState() {
    AdminService.initialize();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Sử dụng hình dạng chữ nhật với bo góc nhẹ
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      backgroundColor: Colors.white,
      // Sử dụng insetPadding lớn hơn để dialog chiếm chiều ngang nhiều hơn (giao diện "chữ Nhật")
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm chủ đề Writing',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 600, // Chiều rộng cố định tạo giao diện chữ nhật
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField('Chủ đề', _topicController),
                const SizedBox(height: 16),
                _buildDropdown(
                  'Danh mục',
                  _categories,
                  _selectedCategory,
                  (String? newValue) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: _submitTopic,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 40),
          ),
          child: const Text(
            'Thêm',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],

    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return SizedBox(
      height: 40,
      child: TextFormField(
        controller: controller,
        decoration: commonInputDecoration(label),
        style: const TextStyle(fontSize: 10),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Vui lòng nhập trường này';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? selectedValue,
      ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.white,
        value: selectedValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
        ),
        items: items
            .map((item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 10)),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _submitTopic() async {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      final topic = _topicController.text.trim();
      final category = _selectedCategory!;
      final id = _uuid.v4();

      try {
        await AdminService().addWritingTopic(id, topic, category);
        if (context.mounted) {
          widget.onAddTopic({
            'id': id,
            'topic': topic,
            'category': category,
          });
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: $e')),
          );
        }
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng nhập đủ thông tin')),
        );
      }
    }
  }

}
