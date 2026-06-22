// Tela de Listagem de Personagens
// Demonstra conhecimento de ListView, paginação e Consumer do Provider

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({Key? key}) : super(key: key);

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Buscar personagens ao abrir a tela
    Future.microtask(() {
      Provider.of<CharacterProvider>(context, listen: false).fetchCharacters();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Método para detectar quando chegou no final da lista (infinite scroll)
  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      final provider = Provider.of<CharacterProvider>(context, listen: false);
      if (provider.hasMorePages &&
          provider.loadingState != LoadingState.loading) {
        provider.fetchCharacters(loadMore: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personagens'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Consumer<CharacterProvider>(
        builder: (context, characterProvider, child) {
          // Estado: Carregando inicial
          if (characterProvider.loadingState == LoadingState.loading &&
              characterProvider.characters.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Estado: Erro
          if (characterProvider.loadingState == LoadingState.error &&
              characterProvider.characters.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erro ao carregar personagens',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(characterProvider.errorMessage),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      characterProvider.reset();
                      characterProvider.fetchCharacters();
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

          // Estado: Sucesso
          return ListView.builder(
            controller: _scrollController,
            itemCount: characterProvider.characters.length +
                (characterProvider.loadingState == LoadingState.loading
                    ? 1
                    : 0),
            itemBuilder: (context, index) {
              // Mostrar indicador de carregamento no final
              if (index == characterProvider.characters.length) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                );
              }

              final character = characterProvider.characters[index];
              return CharacterCard(character: character);
            },
          );
        },
      ),
    );
  }
}

// Widget para exibir cada personagem na lista
class CharacterCard extends StatelessWidget {
  final Character character;

  const CharacterCard({Key? key, required this.character}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navegar para tela de detalhes
        Navigator.pushNamed(
          context,
          '/character-details',
          arguments: character.id,
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // Imagem do personagem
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

              // Informações do personagem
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
                        // Indicador de status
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

              // Ícone de favorito
              Consumer<CharacterProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    icon: Icon(
                      character.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: character.isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () {
                      provider.toggleFavorite(character);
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

  // Função auxiliar para determinar a cor do status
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
