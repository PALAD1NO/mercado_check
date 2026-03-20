import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/common.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return pageScaffold(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD97706), Color(0xFF92400E)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33F59E0B),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_cart_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'MercadoCheck',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
                color: Color(0xFFB45309),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Bem-vindo',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'O que voce gostaria de fazer?',
          style: TextStyle(fontSize: 16, color: Color(0xFF78716C)),
        ),
        const SizedBox(height: 28),
        _ActionCard(
          title: 'Criar Lista',
          subtitle: 'Monte sua lista de compras',
          colors: const [Color(0xFFD97706), Color(0xFF92400E)],
          icon: Icons.playlist_add_rounded,
          onTap: () => context.read<AppState>().setSelectedTabIndex(1),
        ),
        const SizedBox(height: 14),
        _ActionCard(
          title: 'Historico',
          subtitle: 'Veja suas compras passadas',
          colors: const [Color(0xFF10B981), Color(0xFF047857)],
          icon: Icons.history_rounded,
          onTap: () => context.read<AppState>().setSelectedTabIndex(3),
        ),
        const SizedBox(height: 14),
        _ActionCard(
          title: 'No Mercado',
          subtitle: 'Use sua lista enquanto compra',
          colors: const [Color(0xFF64748B), Color(0xFF334155)],
          icon: Icons.shopping_cart_checkout_rounded,
          onTap: () => context.read<AppState>().setSelectedTabIndex(2),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'Organize suas compras',
            style: TextStyle(fontSize: 12, color: Color(0xFFD6D3D1)),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 20,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(46),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withAlpha(188),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white.withAlpha(173),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
