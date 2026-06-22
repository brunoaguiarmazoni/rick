// Tela de Listagem de Locais
// Demonstra paginação similar à de personagens

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({Key? key}) : super(key: key);

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Buscar locais ao abrir a tela
    Future.microtask(() {
      Provider.of<LocationProvider>(context, listen: false).fetchLocations();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      final provider = Provider.of<LocationProvider>(context, listen: false);
      if (provider.hasMorePages &&
          provider.loadingState != LoadingState.loading) {
        provider.fetchLocations(loadMore: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locais'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Consumer<LocationProvider>(
        builder: (context, locationProvider, child) {
          // Estado: Carregando inicial
          if (locationProvider.loadingState == LoadingState.loading &&
              locationProvider.locations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Estado: Erro
          if (locationProvider.loadingState == LoadingState.error &&
              locationProvider.locations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erro ao carregar locais',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(locationProvider.errorMessage),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      locationProvider.reset();
                      locationProvider.fetchLocations();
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
            itemCount: locationProvider.locations.length +
                (locationProvider.loadingState == LoadingState.loading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == locationProvider.locations.length) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                );
              }

              final location = locationProvider.locations[index];
              return LocationCard(location: location);
            },
          );
        },
      ),
    );
  }
}

// Widget para exibir cada local
class LocationCard extends StatelessWidget {
  final Location location;

  const LocationCard({Key? key, required this.location}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navegar para tela de residentes
        Navigator.pushNamed(
          context,
          '/location-residents',
          arguments: location,
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nome do local
              Text(
                location.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Informações do local
              _buildInfoRow('Tipo', location.type),
              const SizedBox(height: 8),
              _buildInfoRow('Dimensão', location.dimension),
              const SizedBox(height: 12),

              // Informações de residentes
              Row(
                children: [
                  const Icon(Icons.people, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  Text(
                    '${location.residents.length} residente(s)',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para exibir informações
  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
