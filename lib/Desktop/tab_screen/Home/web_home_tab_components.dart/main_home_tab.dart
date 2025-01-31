import 'package:flutter/material.dart';
import 'package:my_project/Api/SimulatedConversationService.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/SimulatedConversationDetail.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  List<Map<String, dynamic>>? _dialogues;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchDialogues();
  }

  Future<void> _fetchDialogues() async {
    try {
      _isLoadingNotifier.value = true;
      final dialogues = await SimulatedConversationService.getAllDialogues();
      if (mounted) {
        setState(() {
          _dialogues = dialogues;
        });
      }
    } catch (e) {
      _showErrorSnackBar(e);
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showErrorSnackBar(dynamic error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load dialogue: $error')),
    );
  }

void _navigateToDetail(Map<String, dynamic> dialogue) {
  Navigator.push(
    context, 
    MaterialPageRoute(
      builder: (context) => DialoguePage(dialogue: dialogue)
    )
  );
}

@override
Widget build(BuildContext context) {
  super.build(context);
  return Scaffold(
    backgroundColor: Colors.white,
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _isLoadingNotifier,
            builder: (context, isLoading, child) {
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (_dialogues == null || _dialogues!.isEmpty) {
                return const Center(child: Text('No dialogues available'));
              }
              
              return Expanded(
                child: ListView.builder(
                  itemCount: _dialogues!.length,
                  itemBuilder: (context, index) {
                    Map<String, dynamic> currentDialogue = _dialogues![index];

                    List<String> dialogueKeys = currentDialogue.keys.toList();

                    List<Widget> dialogueWidgets = dialogueKeys.map((dialogueKey) {
                      Map<String, dynamic> dialogue = currentDialogue[dialogueKey];
                      
                      return InforContainer(
                        title: dialogue['title'] ?? 'No Title',
                        buttonText: 'Xem thêm',
                        imagePath: 'assets/images/cardcourseimage/CC001.png',
                        description: 'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                        onButtonPressed: () => _navigateToDetail({dialogueKey: dialogue}),
                      );
                    }).toList();

                    return Column(
                      children: dialogueWidgets,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}


  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }
}
