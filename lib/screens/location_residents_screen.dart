// Tela de Residentes do Local
// Demonstra busca de dados relacionados e navegação encadeada

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';
import '../services/index.dart';

class LocationResidentsScreen extends StatefulWidget {
  final Location location;

  const LocationResidentsScreen({Key? key, required this.location})
    : super(key: key);

  @override
  State<LocationResidentsScreen> createState() =>
      _LocationResidentsScreenState();
}

class _LocationResidentsScreenState extends State<LocationResidentsScreen> {
  late Future<List<Character>> _residentsFuture;

  @override
  void initState() {
    super.initState();
    _residentsFuture = _fetchResidents();
  }

  // Método para buscar residentes do local
  Future<List<Character>> _fetchResidents() async {
    try {
      final characterService = CharacterService();
      final favoritesService = FavoritesService();

      if (widget.location.residents.isEmpty) {
        return [];
      }

      // Buscar personagens residentes
      final characters = await characterService.fetchMultipleCharacters(
        widget.location.residents,
      );

      // Atualizar status de favoritos
      for (var character in characters) {
        final isFav = await favoritesService.isFavorite(character.id);
        character.isFavorite = isFav;
      }

      return characters;
    } catch (e) {
      throw Exception('Erro ao carregar residentes: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Residentes - ${widget.location.name}'),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<Character>>(
        future: _residentsFuture,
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
                  const Text('Erro ao carregar residentes'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _residentsFuture = _fetchResidents();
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

          final residents = snapshot.data ?? [];

          // Estado: Sem residentes
          if (residents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhum residente encontrado',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: const Text('Voltar'),
                  ),
                ],
              ),
            );
          }

          // Estado: Com residentes
          return ListView.builder(
            itemCount: residents.length,
            itemBuilder: (context, index) {
              final resident = residents[index];
              return ResidentCard(resident: resident);
            },
          );
        },
      ),
    );
  }
}

// Widget para exibir cada residente
class ResidentCard extends StatelessWidget {
  final Character resident;

  const ResidentCard({Key? key, required this.resident}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navegar para detalhes do personagem
        Navigator.pushNamed(
          context,
          '/character-details',
          arguments: resident.id,
        );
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
                  resident.image,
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
                      resident.name,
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
                            color: _getStatusColor(resident.status),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          resident.status,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      resident.species,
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
                      resident.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: resident.isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () {
                      provider.toggleFavorite(resident);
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
