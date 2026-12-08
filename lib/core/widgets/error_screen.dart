import 'package:flutter/material.dart';

import 'feed_home_button.dart';

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Erro'),
        actions: const [FeedHomeButton()],
      ),
      body: Center(child: Text(message, textAlign: TextAlign.center)),
    );
  }
}
