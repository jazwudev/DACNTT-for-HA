  import 'package:flutter/material.dart';

  class NewsForum extends StatefulWidget {
    const NewsForum({super.key});

    @override
    State<NewsForum> createState() => _NewsForumState();
  }

  class _NewsForumState extends State<NewsForum> {
    @override
    Widget build(BuildContext context) {
      double screenHeight = MediaQuery.of(context).size.height;

      return Container(
        height:
            screenHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        radius: 15,
                        child: Image.asset(
                          'assets/images/profile.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'username',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const Text(
                            "What's new",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.4,
                              height: 300,
                              decoration: BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(5)),
                              child: Image.asset(
                                'assets/images/gamebuttonimages/finishgame.png',
                                width: 500,
                                height: 500,
                              ),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
            const Divider(
              color: Color(0xfff5f6fc), 
              thickness: 1, 
              height: 20, 
            ),
          ],
        ),
      );
    }
  }
