// Tela Inicial - Informações e Navegação
// Demonstra conhecimento de navegação e estrutura de UI

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guia Rick and Morty'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagem decorativa
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(Icons.person, size: 80, color: Colors.deepPurple),
                ),
              ),
              const SizedBox(height: 24),

              // Título e descrição
              const Text(
                'Bem-vindo ao Guia Rick and Morty',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Explore o universo de Rick and Morty! Conheça personagens fascinantes e descubra os locais mais interessantes da série.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Seção de navegação
              const Text(
                'O que você gostaria de explorar?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              // Botão Personagens
              NavigationButton(
                title: 'Personagens',
                description: 'Conheça os personagens da série',
                icon: Icons.people,
                onPressed: () {
                  Navigator.pushNamed(context, '/characters');
                },
              ),
              const SizedBox(height: 12),

              // Botão Locais
              NavigationButton(
                title: 'Locais',
                description: 'Explore os locais do universo',
                icon: Icons.location_on,
                onPressed: () {
                  Navigator.pushNamed(context, '/locations');
                },
              ),
              const SizedBox(height: 12),

              // Botão Favoritos
              NavigationButton(
                title: 'Favoritos',
                description: 'Seus personagens favoritos',
                icon: Icons.favorite,
                onPressed: () {
                  Navigator.pushNamed(context, '/favorites');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget personalizado para botões de navegação
class NavigationButton extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onPressed;

  const NavigationButton({
    Key? key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: Colors.white),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward, color: Colors.white),
        ],
      ),
    );
  }
}
