// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';

// class VideoTestScreen extends StatefulWidget {
//   const VideoTestScreen({super.key});

//   @override
//   _VideoTestScreenState createState() => _VideoTestScreenState();
// }

// class _VideoTestScreenState extends State<VideoTestScreen> {
//   late VideoPlayerController _controller;
//   String _currentTranscriptText = '';
//   Timer? _transcriptTimer;

//   final List<Map<String, dynamic>> transcript = [
//     {"time": 0, "text": "I think you already know that if you want to improve your English speaking skills"},
//     {"time": 5, "text": "you have to practice right you have to speak studying grammar"},
//     {"time": 10, "text": "you never improve your speaking Listening to English alone will never improve"},
//     {"time": 15, "text": "speaking you have to actually speak but what if you don't have someone"},
//     {"time": 20, "text": "talk to in English how can you practice them well"},
//     {"time": 25, "text": "what's a technique that allows you to learn to speak English by yourself"},
//     {"time": 30, "text": "King partner is required this technique can help improve many aspects"},
//     {"time": 35, "text": "you are spoken English your sentence structure your grammar"},
//     {"time": 40, "text": "Beverly and most importantly your ability to express"},
//     {"time": 45, "text": "what's an ideas effectively so what is the technique well here"},
//     {"time": 50, "text": "what it is learning to speak English through imitation"},
//     {"time": 55, "text": "when I say imitation I'm not talking about repeating after"},
//     {"time": 60, "text": "speakers using the exact same words to improve your pronunciation"},
//     {"time": 65, "text": "I'm talking about something a little more advanced than that here's how it works"},
//     {"time": 70, "text": "you listen to a conversation a story or some kind of speech"},
//     {"time": 75, "text": "and then try to deliver that speech in your own words"},
//     {"time": 80, "text": "is technique in action when I was a child when he was a child"},
//     {"time": 85, "text": "my parents like to pretend like many other parents his parents"},
//     {"time": 90, "text": "turn light many other parents that Santa Claus would bring us presents at Christmas"},
//     {"time": 95, "text": "can parents like to pretend that Santa Claus would bring them presents at Christmas"},
//     {"time": 100, "text": "so when my siblings and I would wake up on Christmas morning so when he and his siblings"},
//     {"time": 105, "text": "wake up on Christmas morning there'll be a bunch of presents from supposedly Santa Claus"},
//     {"time": 110, "text": "play for the fireplace w a bunch of presents from supposedly Santa Claus"},
//     {"time": 115, "text": "sitting in front of the fireplace so that's how it works but that's just one"},
//     {"time": 120, "text": "there are other ways to for example instead of"},
//     {"time": 125, "text": "very small portions of speech like phrases and short sentences"},
//     {"time": 130, "text": "you can imitate larger portions of speech so in this case"},
//     {"time": 135, "text": "you wait until the speaker complete a thought or an idea then pause"},
//     {"time": 140, "text": "can you express that idea yourself another approach is to Simply"},
//     {"time": 145, "text": "listen to the whole speech and then try to deliver that entire speech yourself"},
//     {"time": 150, "text": "so there are several ways to go about it but what I recommend is to combine them"},
//     {"time": 155, "text": "together and I called his approach easy to Heart imitation"},
//     {"time": 160, "text": "easy to Heart imitation is based on the concept of progressive training"},
//     {"time": 165, "text": "my idea is that you start with something easy and then increase the difficulty of the"},
//     {"time": 170, "text": "Siri forcing yourself to get better a number of Studies have found"},
//     {"time": 175, "text": "is it raining to be very effective here's how you can apply this concept"},
//     {"time": 180, "text": "start by imitating small portions of speech first light phrases and"},
//     {"time": 185, "text": "who is this then move on to imitating larger portion of speech"},
//     {"time": 190, "text": "call sentences or even groups of sentences and finally try to"},
//     {"time": 195, "text": "deliver the entire speech on your own this technique offers"},
//     {"time": 200, "text": "any benefits you get to listen and imitate correct English which helps"},
//     {"time": 205, "text": "listen to form sentences properly you get to learn idioms expressions"},
//     {"time": 210, "text": "and other speaking patterns that I use in day-to-day conversations"},
//     {"time": 215, "text": "you get to learn grammar when you imitate other people you're learning grandma"},
//     {"time": 220, "text": "do a process called implicit learning this is the process"},
//     {"time": 225, "text": "sing happens without your awareness this is how babies and children"},
//     {"time": 230, "text": "the grammar rules of the first language when you imitate you don't think"},
//     {"time": 235, "text": "call Grandma you're not trying to understand why the present perfect tense"},
//     {"time": 240, "text": "Justin this situation or in that situation instead"},
//     {"time": 245, "text": "guest on communication on understanding and expressing"},
//     {"time": 250, "text": "tears you still learning Grandma but you're not aware that is happening"},
//     {"time": 255, "text": "this is one of the proper ways to learn grammar"},
//     {"time": 260, "text": "okay that concludes this video to help you get started I've put together a"},
//     {"time": 265, "text": "by step tutorial on this technique if you're interested click here"},
//     {"time": 270, "text": "go to that tutorial"}
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _controller = VideoPlayerController.asset('assets/videos/test_video.mp4')
//       ..initialize().then((_) {
//         setState(() {});
//         _startTranscriptSync();
//       });
//   }

//   void _startTranscriptSync() {
//     _transcriptTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_controller.value.isInitialized) {
//         int currentPositionInSeconds = _controller.value.position.inSeconds;

//         // Tìm transcript phù hợp với thời gian hiện tại
//         var currentTranscript = transcript.lastWhere(
//               (item) => item['time'] <= currentPositionInSeconds,
//           orElse: () => transcript.first,
//         );

//         setState(() {
//           _currentTranscriptText = currentTranscript['text'];
//         });
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     _transcriptTimer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Test Video Player'),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//       ),
//       body: ListView(
//         children: [
//           // Video Player
//           Center(
//             child: FractionallySizedBox(
//               widthFactor: 0.8, // Chiều rộng bằng 80% chiều rộng màn hình
//               child: AspectRatio(
//                 aspectRatio: _controller.value.aspectRatio,
//                 child: VideoPlayer(_controller),
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ElevatedButton(
//                 onPressed: () {
//                   setState(() {
//                     _controller.value.isPlaying
//                         ? _controller.pause()
//                         : _controller.play();
//                   });
//                 },
//                 child: Icon(
//                   _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
//                 ),
//               ),
//             ],
//           ),
//           const Divider(),
//           // Transcript Section
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Text(
//               _currentTranscriptText,
//               style: const TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }