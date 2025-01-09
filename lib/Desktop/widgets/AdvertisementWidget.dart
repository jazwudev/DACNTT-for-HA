// ignore_for_file: library_private_types_in_public_api, deprecated_member_use

import 'package:flutter/material.dart';
import 'dart:async';

class AdvertisementWidget extends StatefulWidget {
  const AdvertisementWidget({super.key});

  @override
  _AdvertisementWidgetState createState() => _AdvertisementWidgetState();
}

class _AdvertisementWidgetState extends State<AdvertisementWidget> {
  Color _currentColor = Colors.blue.withOpacity(0.1);
  final List<Color> _colors = [
    Colors.blue.withOpacity(0.1),
    Colors.red.withOpacity(0.1),
    Colors.green.withOpacity(0.1),
    Colors.orange.withOpacity(0.1),
    Colors.purple.withOpacity(0.1),
    Colors.yellow.withOpacity(0.1),
  ];
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    _startColorChange();
  }

  void _startColorChange() {
    Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        _colorIndex = (_colorIndex + 1) % _colors.length;
        _currentColor = _colors[_colorIndex];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          child: AnimatedContainer(
            duration: const Duration(seconds: 1), 
            color: _currentColor, 
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AdvertisementWidget(),
  ));
}
