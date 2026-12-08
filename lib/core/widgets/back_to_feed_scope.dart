import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BackToFeedScope extends StatelessWidget {
  const BackToFeedScope({
    super.key,
    required this.child,
    this.currentPath,
  });

  final Widget child;
  final String? currentPath;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (currentPath != null && currentPath != '/feed') {
          context.go('/feed');
          return;
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Você já está no feed.'),
            duration: Duration(seconds: 1),
          ),
        );
      },
      child: child,
    );
  }
}
