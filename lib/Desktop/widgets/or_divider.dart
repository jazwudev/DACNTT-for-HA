import 'package:flutter/material.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            indent: 100,
          ),
        ),
        Text(
          ' Or ',
          style: TextStyle(color: Color(0xff595959)),
        ),
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            endIndent: 100,
          ),
        ),
      ],
    );
  }
}
