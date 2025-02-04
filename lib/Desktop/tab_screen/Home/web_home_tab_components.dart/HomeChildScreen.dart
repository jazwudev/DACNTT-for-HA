import 'package:flutter/material.dart';

class Homchildscreen extends StatefulWidget {
  const Homchildscreen({super.key});

  @override
  State<Homchildscreen> createState() => _HomchildscreenState();
}

class _HomchildscreenState extends State<Homchildscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homchildscreen'),
      ),
      body: const Column(
        children: [
          // First Row with horizontal scrollable cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 1')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 2')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 3')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 4')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 5')),
                  ),
                ),
              ],
            ),
          ),

          // Second Row with horizontal scrollable cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 6')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 7')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 8')),
                  ),
                ),
              ],
            ),
          ),

          // Third Row with horizontal scrollable cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 9')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 10')),
                  ),
                ),
                Card(
                  elevation: 4,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Center(child: Text('Card 11')),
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
