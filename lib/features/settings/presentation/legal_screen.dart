import 'package:flutter/material.dart';

import '../../../core/widgets/feed_home_button.dart';

enum LegalType { privacy, terms }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.type});

  final LegalType type;

  @override
  Widget build(BuildContext context) {
    final privacy = type == LegalType.privacy;
    final items = privacy ? _privacyItems : _termsItems;
    return Scaffold(
      appBar: AppBar(
        title: Text(privacy ? 'Política de privacidade' : 'Termos de uso'),
        actions: const [FeedHomeButton()],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              privacy ? 'Privacidade no RareGister' : 'Termos do RareGister',
              style: Theme.of(context).textTheme.headlineMedium,
            );
          }
          final item = items[index - 1];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(item.body),
            ],
          );
        },
      ),
    );
  }
}

const _termsItems = [
  _LegalItem(
    'Uso da comunidade',
    'Use o RareGister para registrar carros de forma respeitosa, sem expor pessoas, placas, endereços residenciais ou propriedades privadas indevidamente.',
  ),
  _LegalItem(
    'Compra e venda de veículos',
    'O RareGister não se responsabiliza por eventuais danos financeiros relacionados à compra e venda de veículos, incluindo pagamentos, documentação, estado do veículo, entrega, golpes, inadimplência ou negociações feitas fora do app.',
  ),
  _LegalItem(
    'Responsabilidade do anunciante',
    'Quem anuncia um veículo para venda declara que as informações publicadas são verdadeiras e que leu e aceitou estes termos antes de exibir telefone ou contato de negociação.',
  ),
  _LegalItem(
    'Moderação',
    'Conteúdos denunciados podem ser revisados, ocultados ou removidos. Contas que fraudarem anúncios, eventos, vendas ou interações podem ser limitadas.',
  ),
];

const _privacyItems = [
  _LegalItem(
    'Dados usados pelo app',
    'O app coleta dados de perfil, publicações, mídia, interações, mensagens, eventos e anúncios necessários para a rede social funcionar.',
  ),
  _LegalItem(
    'Localização aproximada',
    'Localizações de avistamentos são opcionais, aproximadas e deslocadas antes de serem salvas. Nunca publique endereço residencial ou informação sensível.',
  ),
  _LegalItem(
    'E-mails e notificações',
    'E-mails de confirmação e recuperação são enviados pelo Supabase e pelo provedor SMTP configurado. Notificações internas ficam visíveis apenas para o destinatário.',
  ),
];

class _LegalItem {
  const _LegalItem(this.title, this.body);

  final String title;
  final String body;
}
