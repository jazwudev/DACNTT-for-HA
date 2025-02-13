import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/Api/AdminService.dart';

class UpdateWritingTopicDialog extends StatefulWidget {
  final Map<String, dynamic> initialTopic;
  final Function(Map<String, dynamic>) onUpdateTopic;

  const UpdateWritingTopicDialog({
    super.key,
    required this.initialTopic,
    required this.onUpdateTopic,
  });

  @override
  UpdateWritingTopicDialogState createState() =>
      UpdateWritingTopicDialogState();
}

class UpdateWritingTopicDialogState extends State<UpdateWritingTopicDialog> {
  final TextEditingController _topicController = TextEditingController();
  String? _selectedCategory;

  final List<String> _categories = [
    'academic_writing',
    'creative_writing',
    'personal_writing',
  ];

  @override
  void initState() {
    AdminService.initialize();
    super.initState();
    _topicController.text = widget.initialTopic['topic'];
    _selectedCategory = widget.initialTopic['category'];
    if (kDebugMode) {
      print(
          "widget.initialTopic['Category']: ${widget.initialTopic['category']}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chỉnh sửa chủ đề Writing'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            autofillHints: null,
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
            final topic = _topicController.text.trim();
            final category = _selectedCategory;

            if (topic.isNotEmpty && category != null) {
              try {
                await AdminService().updateWritingTopic(
                  widget.initialTopic['id'],
                  topic,
                  category,
                );

                widget.onUpdateTopic({
                  'id': widget.initialTopic['id'],
                  'topic': topic,
                  'category': category,
                });

                if (context.mounted) {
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
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
