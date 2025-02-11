import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xfff5f5f5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Text(
                'Pages',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              SizedBox(width: 4),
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
                    labelText: 'Type here...',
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
              const SizedBox(width: 12),
              Row(
                children: [
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.settings, size: 16),
                    color: Colors.grey,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none, size: 16),
                    color: Colors.grey,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.person_outline, size: 16),
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
