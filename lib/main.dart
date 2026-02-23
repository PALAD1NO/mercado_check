import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/shopping_provider.dart';
import 'screens/home_screen.dart';
import 'screens/create_list_screen.dart';
import 'screens/history_screen.dart';
import 'screens/market_screen.dart';

void main() {
  runApp(const MercadoCheckApp());
}

class MercadoCheckApp extends StatelessWidget {
  const MercadoCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShoppingProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: false,
          scaffoldBackgroundColor: const Color(0xFFF3F1EE),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {

  int _index = 0;

  void navigateTo(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {

    final screens = [
      HomeScreen(onNavigate: navigateTo),
      const CreateListScreen(),
      const HistoryScreen(),
      const MarketScreen(),
    ];

    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 8)
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: navigateTo,
          selectedItemColor: const Color(0xFFC77B4A),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_outlined),
              label: "Criar Lista",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: "Histórico",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              label: "No Mercado",
            ),
          ],
        ),
      ),
    );
  }
}