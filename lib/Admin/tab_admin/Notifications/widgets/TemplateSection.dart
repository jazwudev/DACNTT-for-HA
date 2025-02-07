import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Notifications/widgets/TemplateCard.dart';
import 'package:my_project/Admin/tab_admin/models/NotificationTemplate.dart';

class Templatesection extends StatefulWidget {
  final void Function(NotificationTemplate template) loadTemplate;
  const Templatesection({
    super.key,
    required this.loadTemplate,
  });

  @override
  State<Templatesection> createState() => _TemplatesectionState();
}

class _TemplatesectionState extends State<Templatesection> {
  final List<NotificationTemplate> _templates = [
    const NotificationTemplate(
      title: 'Chào mừng',
      body: 'Chào mừng bạn đến với ứng dụng của chúng tôi!',
      icon: Icons.waving_hand,
    ),
    const NotificationTemplate(
      title: 'Cập nhật mới',
      body: 'Ứng dụng vừa được cập nhật với những tính năng mới!',
      icon: Icons.system_update,
    ),
    const NotificationTemplate(
      title: 'Bảo trì hệ thống',
      body: 'Hệ thống sẽ được bảo trì vào ngày mai từ 2-4h sáng.',
      icon: Icons.engineering,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white, 
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Mẫu thông báo",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _templates.length,
                itemBuilder: (context, index) {
                  final template = _templates[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TemplateCard(
                      template: template,
                      onTap: () => widget.loadTemplate(template),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
