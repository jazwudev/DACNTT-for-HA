import 'package:flutter/material.dart';

class LessonHeader extends StatelessWidget {
  final String selectedSkill;
  final Function(String) onSkillChanged;
  final ValueChanged<String> onSearchChanged;

  const LessonHeader({
    super.key,
    required this.selectedSkill,
    required this.onSkillChanged,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Text(
                'Pages',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 14, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                'Lessons',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 200,
                child: TextField(
  autofillHints: null,
                  cursorColor: const Color(0xFF1c49ff),
                  decoration: InputDecoration(
                    labelText: 'Searching...',
                    labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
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
                    hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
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
                  value: selectedSkill,
                  onChanged: (String? newValue) {
                    onSkillChanged(newValue!);
                  },
                  items: const [
                    'Reading',
                    'Listening',
                    'Speaking',
                    'Writing',
                    'Grammar',
                    'Kiểm tra'
                  ].map<DropdownMenuItem<String>>((String value) {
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
        ],
      ),
    );
  }
}