import 'package:flutter/foundation.dart';

class ChatBoxManager extends ChangeNotifier {
  final List<ChatBoxData> _openChatBoxes = [];

  List<ChatBoxData> get openChatBoxes => _openChatBoxes;

  void openChatBox(String groupId, String groupName) {
    if (!_openChatBoxes.any((chatBox) => chatBox.groupId == groupId)) {
      _openChatBoxes.add(ChatBoxData(groupId: groupId, groupName: groupName));
      notifyListeners();
    }
  }

  void closeChatBox(String groupId) {
    _openChatBoxes.removeWhere((chatBox) => chatBox.groupId == groupId);
    notifyListeners();
  }

  void minimizeChatBox(String groupId) {
    final chatBox = _openChatBoxes.firstWhere((chatBox) => chatBox.groupId == groupId);
    chatBox.isMinimized = true;
    notifyListeners();
  }

  void maximizeChatBox(String groupId) {
    final chatBox = _openChatBoxes.firstWhere((chatBox) => chatBox.groupId == groupId);
    chatBox.isMinimized = false;
    notifyListeners();
  }
}

class ChatBoxData {
  final String groupId;
  final String groupName;
  bool isMinimized;

  ChatBoxData({
    required this.groupId,
    required this.groupName,
    this.isMinimized = false,
  });
}