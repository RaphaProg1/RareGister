import 'package:flutter/material.dart';

class ConfigMissingScreen extends StatelessWidget {
  const ConfigMissingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar Supabase')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded, size: 42),
            SizedBox(height: 16),
            Text(
              'Conexão ausente',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 8),
            Text(
              'Crie um arquivo .env com SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY. '
              'O app não usa service_role e não inicia fluxos reais sem a chave pública.',
            ),
          ],
        ),
      ),
    );
  }
}
