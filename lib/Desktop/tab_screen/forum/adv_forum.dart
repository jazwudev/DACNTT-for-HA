import 'package:flutter/material.dart';

class AdvForum extends StatefulWidget {
  const AdvForum({super.key});

  @override
  State<AdvForum> createState() => _AdvForumState();
}

class _AdvForumState extends State<AdvForum> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[200], // Nền màu xám nhạt để dễ phân biệt
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(0.0), // Khoảng cách xung quanh
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Container đầu tiên
              Container(
                height: 200,
               
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10), // Bo tròn cả 4 góc
                ),
                child: const Center(
                  child: Text(
                    "Part 1",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              // Container thứ hai
              Container(
                height: 200,
                
                decoration: BoxDecoration(
                   color: Colors.white,
                  borderRadius: BorderRadius.circular(10), // Bo tròn cả 4 góc
                ),
                child: const Center(
                  child: Text(
                    "Part 2",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              // Container thứ ba
              Container(
                height: 600,
                
                decoration: BoxDecoration(
                   color: Colors.white,
                  borderRadius: BorderRadius.circular(10), // Bo tròn cả 4 góc
                ),
                child: const Center(
                  child: Text(
                    "Part 3",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
