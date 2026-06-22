// Tela de Personagens Favoritos
// Demonstra conhecimento de gerenciamento de estado persistente

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';
import '../services/index.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Character>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Método para carregar favoritos
  void _loadFavorites() {
    _favoritesFuture = _fetchFavoriteCharacters();
  }

  // Método auxiliar para buscar personagens favoritos
  Future<List<Character>> _fetchFavoriteCharacters() async {
    final favoritesService = FavoritesService();
    final characterService = CharacterService();

    try {
      final favoriteIds = await favoritesService.getFavoriteIds();

      if (favoriteIds.isEmpty) {
        return [];
      }

      // Buscar detalhes de cada personagem favorito
      final characters = await characterService.fetchMultipleCharacters(
        favoriteIds
            .map((id) => 'https://rickandmortyapi.com/api/character/$id')
            .toList(),
      );

      // Marcar como favoritos
      for (var character in characters) {
        character.isFavorite = true;
      }

      return characters;
    } catch (e) {
      throw Exception('Erro ao carregar favoritos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personagens Favoritos'),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<Character>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          // Estado: Carregando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Estado: Erro
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Erro ao carregar favoritos'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadFavorites();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final favorites = snapshot.data ?? [];

          // Estado: Sem favoritos
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhum favorito ainda',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Adicione personagens aos favoritos',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/characters');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: const Text('Explorar Personagens'),
                  ),
                ],
              ),
            );
          }

          // Estado: Com favoritos
          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final character = favorites[index];
              return FavoriteCard(
                character: character,
                onRemove: () {
                  setState(() {
                    _loadFavorites();
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Widget para exibir cada favorito
class FavoriteCard extends StatelessWidget {
  final Character character;
  final VoidCallback onRemove;

  const FavoriteCard({
    Key? key,
    required this.character,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navegar para detalhes
        Navigator.pushNamed(
          context,
          '/character-details',
          arguments: character.id,
        ).then((_) {
          // Recarregar quando voltar (em caso de mudança de favorito)
          onRemove();
        });
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // Imagem
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  character.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.person),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Informações
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getStatusColor(character.status),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          character.status,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      character.species,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Botão remover
              Consumer<CharacterProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () {
                      provider.toggleFavorite(character).then((_) {
                        onRemove();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${character.name} removido dos favoritos',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      });
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return Colors.green;
      case 'dead':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
