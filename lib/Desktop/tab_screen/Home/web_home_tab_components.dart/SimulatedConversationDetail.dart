import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_project/Api/SimulatedConversationService.dart';
import 'package:my_project/Api/UserService.dart';

class DialoguePage extends StatefulWidget {
  final Map<String, dynamic> dialogue;

  const DialoguePage({Key? key, required this.dialogue}) : super(key: key);

  @override
  _DialoguePageState createState() => _DialoguePageState();
}

class _DialoguePageState extends State<DialoguePage> {
  int _currentSceneIndex = 0;
  int _totalScore = 0;
  String? _currentUserId;
  Map<String, dynamic>? _userData;
  late Map<String, dynamic> _dialogueData;
  late String _dialogueKey;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _dialogueKey = widget.dialogue.keys.first;
    _dialogueData = widget.dialogue[_dialogueKey];
    
    _initializeDialogue();
  }

  Future<void> _initializeDialogue() async {
    try {
      _currentUserId = await _getUserId();

      if (_currentUserId != null) {
        _userData = await _userService.getUserProfile(_currentUserId!);
      }
    } catch (e) {
      _handleError('Không thể tải thông tin người dùng', e);
    }
  }

  Future<String?> _getUserId() async {
    return kIsWeb
      ? await _secureStorage.read(key: 'userId')
      : (await SharedPreferences.getInstance()).getString('userId');
  }

  void _navigateScene(bool isNext) {
    setState(() {
      if (isNext && _currentSceneIndex < _getTotalScenes() - 1) {
        _currentSceneIndex++;
        _totalScore += 10;
      } else if (!isNext && _currentSceneIndex > 0) {
        _currentSceneIndex--;
        _totalScore -= 10;
      }
    });

    _saveDialogueProgress();
  }

  Future<void> _saveDialogueProgress() async {
    if (_currentUserId == null) return;
    
    try {
      await SimulatedConversationService.saveUserProgress(
        userId: _currentUserId!,
        dialogueId: _dialogueKey,
        score: _totalScore,
      );
    } catch (e) {
      _handleError('Lỗi lưu tiến trình', e);
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hoàn thành đối thoại'),
        content: Text('Điểm số của bạn: $_totalScore'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _handleError(String message, dynamic error) {
    if (kDebugMode) print('$message: $error');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  int _getTotalScenes() {
    return _dialogueData['scenes'].length;
  }

  @override
  Widget build(BuildContext context) {
    final currentScene = _dialogueData['scenes']['scene${_currentSceneIndex + 1}'];
    final totalScenes = _getTotalScenes();

    return Scaffold(
      appBar: AppBar(
        title: Text(_dialogueData['title']),
        actions: [
          Chip(
            label: Text('Điểm: $_totalScore'),
            backgroundColor: Colors.green[100],
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentSceneIndex + 1) / totalScenes,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation(Colors.blue),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DialogueBubble(
                    text: currentScene['role1'],
                    isUser: false,
                    avatar: Icons.person,
                  ),
                  const SizedBox(height: 20),
                  DialogueBubble(
                    text: currentScene['role2'],
                    isUser: true,
                    avatar: Icons.person_outline,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentSceneIndex > 0)
                  ElevatedButton(
                    onPressed: () => _navigateScene(false),
                    child: const Text('Quay lại'),
                  ),

                ElevatedButton(
                  onPressed: () {
                    if (_currentSceneIndex == totalScenes - 1) {
                      _showCompletionDialog();
                    } else {
                      _navigateScene(true);
                    }
                  },
                  child: Text(
                    _currentSceneIndex < totalScenes - 1 
                      ? 'Tiếp theo' 
                      : 'Hoàn thành',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DialogueBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final IconData avatar;

  const DialogueBubble({
    Key? key,
    required this.text,
    required this.isUser,
    required this.avatar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isUser) _buildAvatar(),
          const SizedBox(width: 8),
          _buildDialogueBubble(),
          if (isUser) const SizedBox(width: 8),
          if (isUser) _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      child: Icon(avatar, size: 20),
      radius: 16,
    );
  }

  Widget _buildDialogueBubble() {
    return Flexible(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: const BoxConstraints(maxWidth: 250),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue[100] : Colors.grey[200],
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
