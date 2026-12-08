import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FeedHomeButton extends StatelessWidget {
  const FeedHomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Voltar ao feed',
      onPressed: () => context.go('/feed'),
      icon: const Icon(Icons.home_outlined),
    );
  }
}
