import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/feed_home_button.dart';

class RareGisterCentralScreen extends StatelessWidget {
  const RareGisterCentralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Central RareGister'),
        actions: const [FeedHomeButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoHeader(
            title: 'RareGister 1.5.4+5',
            body:
                'Hub do app com novidades, guia rápido, status das funções e caminhos úteis para testar a build.',
            icon: Icons.dashboard_customize_outlined,
          ),
          const SizedBox(height: 16),
          _ActionTile(
            icon: Icons.search_rounded,
            title: 'Busca avançada',
            body:
                'Explore por marca, modelo, username, categoria e raridade usando dados reais do Supabase.',
            label: 'Abrir explorar',
            onPressed: () => context.go('/explore'),
          ),
          _ActionTile(
            icon: Icons.map_outlined,
            title: 'Feed perto de mim',
            body:
                'Use o mapa e os filtros de destaque para ver avistamentos com localização aproximada.',
            label: 'Abrir mapa',
            onPressed: () => context.go('/map'),
          ),
          _ActionTile(
            icon: Icons.add_a_photo_outlined,
            title: 'Como publicar',
            body:
                'Adicione foto ou vídeo, escolha marca/modelo, data real do avistamento, cidade/UF e localização apenas se estiver no local.',
            label: 'Criar post',
            onPressed: () => context.go('/create'),
          ),
          _ActionTile(
            icon: Icons.bug_report_outlined,
            title: 'Reportar bug',
            body:
                'Abre o compartilhamento do celular com um texto pronto para você mandar print e detalhes do problema.',
            label: 'Compartilhar relatório',
            onPressed: () => Share.share(
              'Bug no RareGister\n\nO que aconteceu:\n\nTela onde aconteceu:\n\nMeu celular/Android:\n',
              subject: 'Bug no RareGister',
            ),
          ),
          const SizedBox(height: 12),
          const _StatusSection(),
          const SizedBox(height: 12),
          const _HowToSection(),
          const SizedBox(height: 12),
          const _FutureSection(),
        ],
      ),
    );
  }
}

class _InfoHeader extends StatelessWidget {
  const _InfoHeader({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.36),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colorScheme.primary, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(body),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onPressed,
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  const _StatusSection();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Status do app',
      children: const [
        _StatusItem('Login e cadastro por e-mail', true),
        _StatusItem('Perfil, feed, posts, curtidas e comentários', true),
        _StatusItem('DMs internas', true),
        _StatusItem('Stories com mídia', true),
        _StatusItem('Venda com WhatsApp e status vendido', true),
        _StatusItem('Ranking semanal automático', false),
        _StatusItem('Eventos com presença e mapa próprio', false),
        _StatusItem('Premium visual pago', false),
      ],
    );
  }
}

class _HowToSection extends StatelessWidget {
  const _HowToSection();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Como usar',
      children: const [
        _TextItem(
          'Para postar',
          'Use Publicar, selecione foto ou vídeo, informe o carro e escolha a data real do avistamento.',
        ),
        _TextItem(
          'Localização',
          'Ative a localização só se você estiver no lugar do avistamento. Para outra cidade, preencha Cidade e UF.',
        ),
        _TextItem(
          'Venda',
          'Ative “Anunciar este carro para venda”, coloque telefone com DDD e marque vendido quando negociar.',
        ),
        _TextItem(
          'Segurança',
          'Use denunciar em publicações de terceiros. O app não salva coordenada exata.',
        ),
      ],
    );
  }
}

class _FutureSection extends StatelessWidget {
  const _FutureSection();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Ideias preparadas',
      children: const [
        _TextItem(
          'Ranking semanal',
          'Pode somar curtidas, comentários, raridade e posts recentes com uma view SQL.',
        ),
        _TextItem(
          'Conquistas',
          'Selos por primeiro post, perfil completo, carro lendário e seguidores.',
        ),
        _TextItem(
          'Coleções',
          'Listas públicas como “JDM favoritos”, “Clássicos vistos” e “Garagem dos sonhos”.',
        ),
        _TextItem(
          'Eventos',
          'Encontros com data, cidade, mapa, check-in e posts ligados ao evento.',
        ),
        _TextItem(
          'Perfil premium visual',
          'Borda, selo e tema de perfil sem dar vantagem injusta no feed.',
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  const _StatusItem(this.label, this.ready);

  final String label;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ready ? Icons.check_circle_outline : Icons.schedule_outlined,
        color: ready
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: Text(label),
      subtitle: Text(ready ? 'Disponível' : 'Planejado'),
    );
  }
}

class _TextItem extends StatelessWidget {
  const _TextItem(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(body),
        ],
      ),
    );
  }
}
