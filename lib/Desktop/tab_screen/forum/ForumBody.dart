import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zap/Desktop/tab_screen/forum/ChatBox/ChatBox.dart';
import 'package:zap/Desktop/tab_screen/forum/ChatBox/ChatBoxManager.dart';
import 'package:zap/Desktop/tab_screen/forum/adv_forum.dart';
import 'package:zap/Desktop/tab_screen/forum/news_forum.dart';

class ForumBody extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ForumBody({
    super.key, this.userData, 
  });

  @override
  State<ForumBody> createState() => _ForumBodyState();
}

class _ForumBodyState extends State<ForumBody> {
  Map<String, dynamic>? selectedConversation;
  final ChatBoxManager chatBoxManager = ChatBoxManager();

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: screenHeight,
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: NewsForum(userData: widget.userData),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 1,
                      child: AdvForum(
                        onConversationSelected: (conversation) {
                          chatBoxManager.openChatBox(conversation['_id'], conversation['name']);
                        }, 
                        userId: widget.userData!['uid'],
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: ChangeNotifierProvider.value(
              value: chatBoxManager,
              child: Consumer<ChatBoxManager>(
                builder: (context, chatBoxManager, child) {
                  return Column(
                    children: chatBoxManager.openChatBoxes.map((chatBoxData) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ChatBox(
                          key: ValueKey(chatBoxData.groupId),
                          groupId: chatBoxData.groupId,
                          groupName: chatBoxData.groupName,
                          isMinimized: chatBoxData.isMinimized,
                          onClose: () => chatBoxManager.closeChatBox(chatBoxData.groupId),
                          onMinimize: () => chatBoxManager.minimizeChatBox(chatBoxData.groupId),
                          onMaximize: () => chatBoxManager.maximizeChatBox(chatBoxData.groupId), 
                          userData: widget.userData,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}