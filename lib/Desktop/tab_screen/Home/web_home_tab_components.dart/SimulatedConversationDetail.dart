import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_project/Api/SimulatedConversationService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';

class DialoguePage extends StatefulWidget {
  final Map<String, dynamic> dialogue;

  const DialoguePage({super.key, required this.dialogue});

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
  List<Map<String, dynamic>> _displayedDialogues =
      []; // Danh sách các câu thoại đã hiển thị
  int _currentDialogueIndex = 0; // Theo dõi câu thoại hiện tại trong scene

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
      if (isNext) {
        if (_currentDialogueIndex < 1) {
          // Hiển thị câu thoại tiếp theo trong scene hiện tại
          _currentDialogueIndex++;
          _addDialogueToDisplay();
        } else if (_currentSceneIndex < _getTotalScenes() - 1) {
          // Chuyển sang scene tiếp theo
          _currentSceneIndex++;
          _currentDialogueIndex = 0;
          _addDialogueToDisplay();
          _totalScore += 10;
        }
      } else {
        if (_currentDialogueIndex > 0) {
          _currentDialogueIndex--;
          _displayedDialogues.removeLast();
        } else if (_currentSceneIndex > 0) {
          _currentSceneIndex--;
          _currentDialogueIndex = 1;
          _displayedDialogues.removeLast();
          _totalScore -= 10;
        }
      }
    });

    _saveDialogueProgress();
  }

  void _addDialogueToDisplay() {
    final currentScene =
        _dialogueData['scenes']['scene${_currentSceneIndex + 1}'];

    if (_displayedDialogues.isEmpty) {
      _displayedDialogues.add({'text': currentScene['role1'], 'isUser': false});
    }

    final dialogues = [
      {'text': currentScene['role1'], 'isUser': false},
      {'text': currentScene['role2'], 'isUser': true},
    ];

    if (_currentDialogueIndex < dialogues.length) {
      _displayedDialogues.add(dialogues[_currentDialogueIndex]);
    }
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: Colors.white,
        title: const Text(
          'Hoàn thành đối thoại',
          style: TextStyle(fontSize: 16),
        ),
        content: Text(
          'Điểm số của bạn: $_totalScore',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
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
    final totalScenes = _getTotalScenes();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(EvaIcons.arrowBack, color: Color(0xffafafaf)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _dialogueData['title'],
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          Chip(
            label: Text('Điểm: $_totalScore'),
            backgroundColor: Colors.green[100],
          ),
        ],
      ),
      body: Column(
        children: [
          // Phần Dialog (nội dung đối thoại)
          Expanded(
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.5,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: (_currentSceneIndex + 1) / totalScenes,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation(Colors.green),
                    ),
                    const SizedBox(height: 16.0),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _displayedDialogues.length,
                        itemBuilder: (context, index) {
                          final dialogue = _displayedDialogues[index];
                          return DialogueBubble(
                            text: dialogue['text'],
                            isUser: dialogue['isUser'],
                            avatar: dialogue['isUser']
                                ? EvaIcons.personOutline
                                : EvaIcons.person,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.grey.withOpacity(0.2),
                  width: 1.0,
                ),
              ),
            ),
            child: Row(
              children: [
                if (_currentDialogueIndex > 0 || _currentSceneIndex > 0)
                  TextButton(
                    onPressed: () => _navigateScene(false),
                    child: const Text(
                      'Quay lại',
                      style: TextStyle(
                          color: Color(0xffafafaf),
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                  ),
                Spacer(),
                ElevatedButton(
                  onPressed: () {
                    if (_currentSceneIndex == totalScenes - 1 &&
                        _currentDialogueIndex == 1) {
                      _showCompletionDialog();
                    } else {
                      _navigateScene(true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1cb0f6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _currentSceneIndex < totalScenes - 1 ||
                            _currentDialogueIndex < 1
                        ? 'Tiếp theo'
                        : 'Hoàn thành',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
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
    super.key,
    required this.text,
    required this.isUser,
    required this.avatar,
  });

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
      radius: 16,
      child: Icon(avatar, size: 20),
    );
  }

  Widget _buildDialogueBubble() {
    return Flexible(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: const BoxConstraints(maxWidth: 250),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xff1cb0f6) : const Color(0xffe5e5e5),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
