import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/shopping_session.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/shopping_widgets.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  String? _expandedId;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final sessions = appState.sessions;
    final formatter = DateFormat("dd 'de' MMM, yyyy", 'pt_BR');

    return pageScaffold(
      children: [
        const SizedBox(height: 8),
        const SectionHeader(
          title: 'Historico',
          subtitle: 'Suas compras anteriores',
        ),
        const SizedBox(height: 18),
        if (sessions.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Nenhuma compra registrada',
            subtitle: 'Finalize uma compra no mercado para ver aqui',
          )
        else
          ...sessions.map(
            (session) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _SessionCard(
                session: session,
                isExpanded: _expandedId == session.id,
                formatter: formatter,
                onToggle: () {
                  setState(() {
                    _expandedId = _expandedId == session.id ? null : session.id;
                  });
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.isExpanded,
    required this.formatter,
    required this.onToggle,
  });

  final ShoppingSession session;
  final bool isExpanded;
  final DateFormat formatter;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.store_rounded,
                    color: Color(0xFF059669),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.marketName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF292524),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_outlined,
                            size: 14,
                            color: Color(0xFFD6D3D1),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatter.format(session.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFA8A29E),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  formatCurrency(appState.currencySymbol, session.total),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C1917),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF5F5F4)),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () async {
                      await appState.reuseSession(session);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Lista reutilizada com precos zerados'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reutilizar'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => appState.deleteSession(session.id),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Color(0xFFEF4444),
                    ),
                    label: const Text(
                      'Remover',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onToggle,
                    icon: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                    ),
                    label: Text(isExpanded ? 'Fechar' : 'Ver itens'),
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              color: const Color(0xFFFAFAF9),
              child: Column(
                children: [
                  for (final item in session.items)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFF0EDEA)),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${item.quantity}x',
                              style: const TextStyle(
                                color: Color(0xFFA8A29E),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(color: Color(0xFF44403C)),
                            ),
                          ),
                          Text(
                            formatCurrency(appState.currencySymbol, item.price),
                            style: const TextStyle(
                              color: Color(0xFF78716C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}
