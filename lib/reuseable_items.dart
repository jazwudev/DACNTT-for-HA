import 'package:flutter/material.dart';

final ButtonStyle customElevatedButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF1c49ff),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);
final ButtonStyle customEmailButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFFd0011c),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final ButtonStyle customGoogleButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFFFFFFFF),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final ButtonStyle customFacebookButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF3a5997),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final InputDecoration customTextFieldDecoration = InputDecoration(
  filled: true,
  fillColor: const Color(0xFFD9D9D9),
  hintStyle: const TextStyle(
    color: Colors.grey,
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(50),
    borderSide: BorderSide.none,
  ),
  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

class ReusableCard extends StatelessWidget {
  final String title;

  final Color color;
  final VoidCallback onTap;

  const ReusableCard({
    Key? key,
    required this.title,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        color: color,
        child: Container(
          alignment: Alignment.center,
          height: MediaQuery.of(context).size.height * 0.08,
          child: ListTile(
            // contentPadding: const EdgeInsets.all(16),

            title: Text(
              title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold),
            ),
            // subtitle: Text(
            //   subtitle,
            //   style: const TextStyle(
            //     color: Colors.white70,
            //     fontSize: 12,
            //   ),
            // ),
          ),
        ),
      ),
    );
  }
}
