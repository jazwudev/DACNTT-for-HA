import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AudioSection extends StatelessWidget {
  final String audioUrl;
  final bool isPlaying;
  final Function() onPlayPause;

  const AudioSection({
    super.key,
    required this.audioUrl,
    required this.isPlaying,
    required this.onPlayPause,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Audio",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: FaIcon(
                isPlaying
                    ? FontAwesomeIcons.volumeHigh
                    : FontAwesomeIcons.volumeXmark,
                size: 30,
              ),
              onPressed: onPlayPause,
            ),
          ],
        ),
      ),
    );
  }
}
