import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Api/VideoService.dart';
import 'package:my_project/Desktop/tab_screen/forum/RepublicAppBar.dart';
import 'package:my_project/Desktop/tab_screen/forum/RepublicBody.dart';
import 'package:my_project/Desktop/tab_screen/forum/RepublicFloatingButton.dart';

class Forum extends StatefulWidget {
  const Forum({super.key});

  @override
  State<Forum> createState() => _ForumState();
}

class _ForumState extends State<Forum> {
  late Future<Map<String, dynamic>> _userInfo;



  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();

    
  }

  Future<Map<String, dynamic>> _loadUserInfo() async {
    try {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      String? userId = await secureStorage.read(key: 'userId');
      if (userId == null) {
        throw 'User not found';
      }
      return await UserService().getUserProfile(userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      appBar: RepublicAppBar(userInfo: _userInfo),
      body: const RepublicBody(),
      floatingActionButton: RepublicFloatingButton(userInfo: _userInfo),
    );
  }
}