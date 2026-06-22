// Serviço para requisições HTTP à API Rick and Morty - Locais
// Demonstra conhecimento de Futures, Async/Await e tratamento de erros

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/index.dart';

// Classe para gerenciar requisições HTTP para Locais
class LocationService {
  static const String baseUrl = 'https://rickandmortyapi.com/api/location';

  // Método assíncrono para buscar lista de locais
  Future<List<Location>> fetchLocations(int page) async {
    try {
      final String url = '$baseUrl?page=$page';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List<dynamic> results = json['results'] ?? [];

        return results
            .map((data) => Location.fromJson(data as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erro ao carregar locais: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }

  // Método para buscar detalhes de um local específico
  Future<Location> fetchLocationById(int id) async {
    try {
      final String url = '$baseUrl/$id';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return Location.fromJson(json);
      } else {
        throw Exception('Erro ao carregar local: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }
}
