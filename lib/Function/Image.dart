import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<Uint8List?> _loadImage(String imageUrl) async {
  try {
    final response = await http.get(Uri.parse(imageUrl));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      throw Exception('Failed to load image');
    }
  } catch (e) {
    print('Error loading image: $e');
    return null;
  }
}

Widget _buildAvatar(String? imageUrl) {
  if (imageUrl == null) {
    return const Icon(
      Icons.person,
      size: 60,
      color: Colors.white,
    );
  }

  return FutureBuilder<Uint8List?>(
    future: _loadImage(imageUrl),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const CircularProgressIndicator();
      } else if (snapshot.hasError || snapshot.data == null) {
        return const Icon(
          Icons.error_outline,
          size: 60,
          color: Colors.red,
        );
      } else {
        return CircleAvatar(
          radius: 50,
          backgroundColor: Colors.blueAccent,
          backgroundImage: MemoryImage(snapshot.data!), // Hiển thị từ dữ liệu byte
        );
      }
    },
  );
}
