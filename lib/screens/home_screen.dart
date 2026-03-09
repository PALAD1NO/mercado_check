import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget buildButton({
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
    required int index,
  }) {
    return GestureDetector(
      onTap: () => widget.onNavigate(index),
      child: Container(
        height: 120, // 🔹 BOTÃO MAIOR
        margin: const EdgeInsets.symmetric(vertical: 18),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          color: color.withOpacity(0.85),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22, // 🔹 TEXTO MAIOR
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          /// IMAGEM DE FUNDO
          Positioned.fill(
            child: Image.asset(
              "assets/background.png",
              fit: BoxFit.cover,
            ),
          ),

          /// CAMADA ESCURA SUAVE
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.30),
            ),
          ),

          /// CONTEÚDO
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 50),

                      const Text(
                        "Bem Vindo",
                        style: TextStyle(
                          fontSize: 38, // 🔹 MAIOR
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 14),

                      const Text(
                        "O que você gostaria de fazer?",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 20, // 🔹 MAIOR
                        ),
                      ),

                      const Spacer(),

                      buildButton(
                        color: const Color(0xFFC77B4A),
                        icon: Icons.list_alt_outlined,
                        title: "Criar Lista",
                        subtitle:
                            "Monte sua lista de compras",
                        index: 1,
                      ),

                      buildButton(
                        color: const Color(0xFF7C9C8E),
                        icon: Icons.history,
                        title: "Verificar Histórico",
                        subtitle:
                            "Veja suas compras passadas",
                        index: 2,
                      ),

                      buildButton(
                        color: const Color(0xFF5D6D7E),
                        icon:
                            Icons.shopping_cart_outlined,
                        title: "No Mercado",
                        subtitle:
                            "Use sua lista enquanto compra",
                        index: 3,
                      ),

                      const Spacer(flex: 2),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}