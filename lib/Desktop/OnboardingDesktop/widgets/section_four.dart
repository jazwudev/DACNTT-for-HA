import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SectionFour extends StatelessWidget {
  const SectionFour({super.key});

  @override
  Widget build(BuildContext context) {
    // Lấy chiều rộng màn hình
    final double screenWidth = MediaQuery.of(context).size.width;
    // Điều chỉnh padding dựa trên kích thước màn hình
    final double horizontalPadding = screenWidth < 600 ? 20.0 : 100.0;

    return Container(
      width: double.infinity,
      color: Color(0xfff5f5f5),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Phần nội dung văn bản
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Start your journey towards mastering the English language today!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff12205a),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.only(left: 100.0, right: 100),
                    child: Text(
                      "Our comprehensive English courses are tailored for all levels, from beginners to advanced learners. Enjoy interactive lessons, expert guidance, and a supportive community to help you achieve fluency.",
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xff666666),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Container(
              height: 300,
              width: screenWidth < 800 ? screenWidth * 0.8 : screenWidth * 0.5,
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(100),
                  topRight: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(100),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(100),
                  topRight: Radius.circular(15),
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(100),
                ),
                child: Image.network(
                  "https://studyinternational.com/wp-content/uploads/2015/08/news_shutterstock_112421051.jpg",
                  headers: {"User-Agent": "Mozilla/5.0"},
                  fit: BoxFit.cover,
                  loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    } else {
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1)
                              : null,
                        ),
                      );
                    }
                  },
                  errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Center(child: Text("Failed to load image"));
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),
            Wrap(
              spacing: 30,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                _buildFeatureContainer(
                  icon: FontAwesomeIcons.globe,
                  title: "Interactive Lessons",
                  description:
                      "Engage in interactive lessons designed to improve your speaking, listening, and writing skills.",
                ),
                _buildFeatureContainer(
                  icon: FontAwesomeIcons.userGraduate,
                  title: "Expert Guidance",
                  description:
                      "Learn from experienced instructors who provide personalized feedback and support.",
                ),
                _buildFeatureContainer(
                  icon: FontAwesomeIcons.peopleGroup,
                  title: "Supportive Community",
                  description:
                      "Join a community of learners to practice and improve your English together.",
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Hàm xây dựng container
  Widget _buildFeatureContainer({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).toInt()),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50, color: const Color(0xff12205a)),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xff12205a),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff666666),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
