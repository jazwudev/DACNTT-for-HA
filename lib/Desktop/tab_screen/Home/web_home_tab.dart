import 'package:flutter/material.dart';
import 'package:zap/Desktop/tab_screen/Home/web_home_tab_components.dart/main_home_tab.dart';

class WebHomeTab extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const WebHomeTab({
    super.key, 
    this.userData
  });

  @override
  State<WebHomeTab> createState() => _WebHomeTabState();
}

class _WebHomeTabState extends State<WebHomeTab> {
  final String _current = 'home';

  List<Map<String, dynamic>>? listeningExercises;

  String errorMessage = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Widget currentScreen;
    switch (_current) {
      default:
        currentScreen = _buildHomeScreen();
    }

    return Scaffold(
      body: currentScreen,
    );
  }

  Widget _buildHomeScreen() {
    return HomeScreen(userData: widget.userData);
  }
}
