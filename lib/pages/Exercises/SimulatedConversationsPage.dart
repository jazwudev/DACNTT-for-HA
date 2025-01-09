// ignore_for_file: use_build_context_synchronously, library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';

class SimulatedConversationsPage extends StatefulWidget {

  const SimulatedConversationsPage({super.key});

  @override
  _SimulatedConversationsPageState createState() => _SimulatedConversationsPageState();
}

class _SimulatedConversationsPageState extends State<SimulatedConversationsPage> {
  List<Map<String, dynamic>> conversations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchConversations();
  }

  Future<void> fetchConversations() async {
    try {
      final data = await ExerciseService().getSimulatedConversations();
      setState(() {
        conversations = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulated Conversations'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                return ListTile(
                  title: Text(conversation['title'] ?? 'No Title'),
                  subtitle: Text('Participants: ${conversation['participants']?.join(', ') ?? 'Unknown'}'),
                  onTap: () {
                    // Handle navigation to detailed conversation view
                  },
                );
              },
            ),
    );
  }
}