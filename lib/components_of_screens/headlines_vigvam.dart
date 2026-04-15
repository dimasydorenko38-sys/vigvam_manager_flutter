import 'package:flutter/cupertino.dart';

import '../configurations/constants.dart';

class HeadlinesVigvam extends StatelessWidget {
  final String text;
  final double fontSize;

  const HeadlinesVigvam({super.key, required this.text, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          height: 1.25,
          color: VigVamColors.primaryTextColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
