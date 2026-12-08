import 'package:flutter/material.dart';

import 'feed_home_button.dart';

class UserNotFoundScreen extends StatelessWidget {
  const UserNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuário não encontrado'),
        actions: const [FeedHomeButton()],
      ),
      body: const Center(
        child: Text('Esse perfil não existe ou foi removido.'),
      ),
    );
  }
}
