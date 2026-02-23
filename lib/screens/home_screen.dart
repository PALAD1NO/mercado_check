import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  Widget button({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
    required int index,
  }) {
    return GestureDetector(
      onTap: () => onNavigate(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.white70)),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bem vindo",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text("O que você gostaria de fazer?",
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),

            // IMPORTANTE: ÍNDICES CORRETOS
            button(
              color: const Color(0xFFC77B4A),
              icon: Icons.list_alt_outlined,
              title: "Criar Lista",
              subtitle: "Monte sua lista de compras",
              index: 1, // Tela Criar Lista
            ),

            button(
              color: const Color(0xFF7C9C8E),
              icon: Icons.history,
              title: "Verificar Histórico",
              subtitle: "Veja suas compras passadas",
              index: 2, // Tela Histórico
            ),

            button(
              color: const Color(0xFF5D6D7E),
              icon: Icons.shopping_cart_outlined,
              title: "No Mercado",
              subtitle: "Use sua lista enquanto compra",
              index: 3, // Tela No Mercado
            ),
          ],
        ),
      ),
    );
  }
}