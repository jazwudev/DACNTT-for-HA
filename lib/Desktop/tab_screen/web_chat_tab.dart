import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/WordButton.dart';

class WebChatTab extends StatelessWidget {
  const WebChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Padding(
                      padding:
                          EdgeInsets.only(left: 128.0, top: 32.0, bottom: 16),
                      child: Text(
                        'Danh sách từ vựng',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xffafafaf),
                        ),
                      ),
                    ),
                    // Đặt GridView vào một SingleChildScrollView để có thể cuộn
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 128.0,
                          right: 32.0,
                          top: 16.0,
                        ),
                        child: SingleChildScrollView(
                          child: GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 16.0,
                              mainAxisSpacing: 16.0,
                            ),
                            itemCount: 15,
                            itemBuilder: (context, index) {
                              return Wordbutton(
                                title: 'Từ vựng ${index + 1}',
                                description: 'Mô tả ${index + 1}',
                                onPressed: () {},
                              );
                            },
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
                  children: [
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {
                        print('Button pressed');
                      },
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {
                        print('Button pressed');
                      },
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {
                        print('Button pressed');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
