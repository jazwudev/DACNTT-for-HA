import 'package:flutter/material.dart';
import 'package:my_project/Api/AdminService.dart';

class AddWritingTopicDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAddTopic;

  const AddWritingTopicDialog({super.key, required this.onAddTopic});

  @override
  _AddWritingTopicDialogState createState() => _AddWritingTopicDialogState();
}

class _AddWritingTopicDialogState extends State<AddWritingTopicDialog> {
  final TextEditingController _topicController = TextEditingController();
  String? _selectedCategory;

  @override
  void initState() {
    AdminService.initialize();
    super.initState();
  }

  final List<String> _categories = [
    'academic_writing',
    'creative_writing',
    'personal_writing',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm chủ đề Writing'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _topicController,
            decoration: const InputDecoration(labelText: 'Chủ đề'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Danh mục',
              border: OutlineInputBorder(),
            ),
            items: _categories.map((String category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCategory = newValue;
              });
            },
            hint: const Text('Chọn danh mục'),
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
          onPressed: () async {
            final topic = _topicController.text;
            final category = _selectedCategory;

            if (topic.isNotEmpty && category != null) {
              try {
                await AdminService().addWritingTopic('1', topic, category);

                widget.onAddTopic({
                  'id': '1',
                  'topic': topic,
                  'category': category,
                });

                Navigator.of(context).pop();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi: $e')),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vui lòng nhập đủ thông tin')),
              );
            }
          },
          child: const Text('Thêm'),
        ),
      ],
    );
  }
}