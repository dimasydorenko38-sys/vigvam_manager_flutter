import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // Додали імпорт матеріалу для роботи з Theme

class VigVamHeadlines extends StatelessWidget {
  final String text;
  final double fontSize;

  const VigVamHeadlines({super.key, required this.text, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    // 🚀 ПІДКЛЮЧАЄМО ТЕМУ З MAIN.DART
    final theme = Theme.of(context);

    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleLarge,
      ),
    );
  }
}