import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/forum/ChatBox.dart';
import 'package:my_project/Desktop/tab_screen/forum/ForumAppBar.dart';
import 'package:my_project/Desktop/tab_screen/forum/ForumBody.dart';

class Forum extends StatefulWidget {
  final String groupId;
  final String groupName;

  const Forum({super.key, required this.groupId, required this.groupName});

  @override
  State<Forum> createState() => _ForumState();
}

class _ForumState extends State<Forum> {
  late Future<Map<String, dynamic>> _userInfo;
  String? _currentGroupId;
  String? _currentGroupName;
  final List<Map<String, String>> _openChatBoxes = [];

  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();
    _currentGroupId = widget.groupId;
    _currentGroupName = widget.groupName;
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

  void _onDataReceived(String groupId, String groupName) {
    setState(() {
      _currentGroupId = groupId;
      _currentGroupName = groupName;
      _openChatBoxes.add({'groupId': groupId, 'groupName': groupName});
    });
  }

  void _closeChatBox(String groupId) {
    setState(() {
      _openChatBoxes.removeWhere((chatBox) => chatBox['groupId'] == groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(16), 
        topRight: Radius.circular(16),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xfff2f4fa),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: RepublicAppBar(
            userInfo: _userInfo,
            onDataReceived: _onDataReceived,
          ),
        ),
        body: Stack(
          children: [
            RepublicBody(
              userInfo: _userInfo,
            ),
            ..._openChatBoxes.map((chatBox) {
              return Positioned(
                right: 20,
                bottom: 20,
                child: ChatBox(
                  groupId: chatBox['groupId']!,
                  groupName: chatBox['groupName']!,
                  onClose: () => _closeChatBox(chatBox['groupId']!),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
