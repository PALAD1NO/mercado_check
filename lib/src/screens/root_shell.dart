import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'tabs/create_list_tab.dart';
import 'tabs/history_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/market_tab.dart';
import 'tabs/stats_tab.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final List<Widget> _tabs = const [
    HomeTab(),
    CreateListTab(),
    MarketTab(),
    HistoryTab(),
    StatsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currentIndex = appState.selectedTabIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!appState.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [
                  Color(0xFF101410),
                  Color(0xFF141A14),
                  Color(0xFF182018),
                ]
              : const [
                  Color(0xFFF8FAF1),
                  Color(0xFFF2F4EA),
                  Color(0xFFEEF2E6),
                ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: currentIndex, children: _tabs),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF171D17).withAlpha(242)
                    : const Color(0xFFFDFDFB).withAlpha(242),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2A342A)
                      : const Color(0xFFE1E7D8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? const Color(0x26000000)
                        : const Color(0x140F170F),
                    blurRadius: 24,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: currentIndex,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                indicatorColor: const Color(0xFFE7EEE0),
                height: 78,
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                onDestinationSelected: (index) {
                  context.read<AppState>().setSelectedTabIndex(index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Inicio',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.checklist_rtl_outlined),
                    selectedIcon: Icon(Icons.checklist_rounded),
                    label: 'Listas',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shopping_cart_outlined),
                    selectedIcon: Icon(Icons.shopping_cart_rounded),
                    label: 'Mercado',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.history_outlined),
                    selectedIcon: Icon(Icons.history_rounded),
                    label: 'Historico',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.pie_chart_outline_rounded),
                    selectedIcon: Icon(Icons.pie_chart_rounded),
                    label: 'Stats',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
