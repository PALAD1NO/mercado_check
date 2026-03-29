import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/shopping_widgets.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 420;
    final appState = context.watch<AppState>();
    final now = DateTime.now();
    final currentMonthLabel = DateFormat('MMMM', 'pt_BR').format(now).toUpperCase();
    final currentMonthTotal = appState.sessions
        .where(
          (session) =>
              session.date.year == now.year && session.date.month == now.month,
        )
        .fold<double>(0, (sum, session) => sum + session.total);

    return pageScaffold(
      children: [
        const SizedBox(height: 4),
        _TopBar(compact: compact),
        const SizedBox(height: 22),
        _HeroCard(compact: compact),
        const SizedBox(height: 18),
        _ActionPanel(
          title: 'Criar Lista',
          subtitle: 'Monte sua lista de compras',
          cta: 'Comecar agora',
          icon: Icons.checklist_rounded,
          accent: const Color(0xFF1F7A31),
          ghostIcon: Icons.format_list_bulleted_rounded,
          onTap: () => context.read<AppState>().setSelectedTabIndex(1),
        ),
        const SizedBox(height: 18),
        _ActionPanel(
          title: 'No Mercado',
          subtitle: 'Use sua lista enquanto compra',
          cta: 'Ativar modo carrinho',
          icon: Icons.shopping_cart_rounded,
          accent: const Color(0xFF226E2C),
          ghostIcon: Icons.shopping_cart_checkout_rounded,
          onTap: () => context.read<AppState>().setSelectedTabIndex(2),
        ),
        const SizedBox(height: 18),
        _ActionPanel(
          title: 'Historico',
          subtitle: 'Veja suas compras passadas',
          cta: 'Abrir historico',
          icon: Icons.history_rounded,
          accent: const Color(0xFF556B78),
          ghostIcon: Icons.history_toggle_off_rounded,
          footer: _HistoryFooter(
            monthLabel: currentMonthLabel,
            totalLabel: formatCurrency(
              appState.currencySymbol,
              currentMonthTotal,
            ),
          ),
          onTap: () => context.read<AppState>().setSelectedTabIndex(3),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0E2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.checklist_rtl_rounded,
            color: Color(0xFF1F7A31),
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            'Mercado Check',
            style: TextStyle(
              fontSize: compact ? 22 : 28,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF116C25),
              letterSpacing: -0.9,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(0),
        child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          compact ? 22 : 28,
          compact ? 26 : 30,
          compact ? 22 : 28,
          compact ? 24 : 28,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFD8DDD1),
              Color(0xFFC8CEC0),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ola, vamos organizar\nsuas idas ao mercado?',
              style: TextStyle(
                fontSize: compact ? 28 : 38,
                height: 1.02,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF243029),
                letterSpacing: -1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.icon,
    required this.accent,
    required this.ghostIcon,
    required this.onTap,
    this.footer,
  });

  final String title;
  final String subtitle;
  final String cta;
  final IconData icon;
  final Color accent;
  final IconData ghostIcon;
  final VoidCallback onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 420;

    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: const Color(0xFFFDFDFB),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFE4E8DA)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x120F170F),
              blurRadius: 28,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 20,
              top: 20,
              child: Icon(
                ghostIcon,
                size: compact ? 94 : 124,
                color: const Color(0xFFF1F3EC),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 20 : 24,
                compact ? 20 : 24,
                compact ? 20 : 24,
                compact ? 22 : 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: compact ? 62 : 68,
                    height: compact ? 62 : 68,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withAlpha(48),
                          blurRadius: 22,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 30),
                  ),
                  SizedBox(height: compact ? 28 : 32),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: compact ? 24 : 28,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E2620),
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: compact ? 15 : 16,
                      color: const Color(0xFF566056),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        cta,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, color: accent, size: 20),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 22),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryFooter extends StatelessWidget {
  const _HistoryFooter({
    required this.monthLabel,
    required this.totalLabel,
  });

  final String monthLabel;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOTAL $monthLabel',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF657165),
                ),
              ),
              SizedBox(height: 6),
              Text(
                totalLabel,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F7A31),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4EC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.payments_outlined,
            color: Color(0xFF1F7A31),
            size: 30,
          ),
        ),
      ],
    );
  }
}
