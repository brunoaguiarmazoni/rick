// Serviço para requisições HTTP à API Rick and Morty
// Demonstra conhecimento de Futures, Async/Await e Null Safety

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/index.dart';

// Classe para gerenciar requisições HTTP para Personagens
class CharacterService {
  static const String baseUrl = 'https://rickandmortyapi.com/api/character';

  // Método assíncrono para buscar lista de personagens
  // Conceito: Future, Async/Await, Null Safety
  Future<List<Character>> fetchCharacters(int page) async {
    try {
      // Construir URL com paginação
      final String url = '$baseUrl?page=$page';

      // Requisição HTTP
      final response = await http.get(Uri.parse(url));

      // Tratamento de erros HTTP
      if (response.statusCode == 200) {
        // Desserialização de JSON
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List<dynamic> results = json['results'] ?? [];

        // Mapeamento de dados - Conceito de Coleções
        return results
            .map((data) => Character.fromJson(data as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erro ao carregar personagens: ${response.statusCode}');
      }
    } catch (e) {
      // Tratamento de exceções
      throw Exception('Erro na requisição: $e');
    }
  }

  // Método assíncrono para buscar detalhes de um personagem específico
  Future<Character> fetchCharacterById(int id) async {
    try {
      final String url = '$baseUrl/$id';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return Character.fromJson(json);
      } else {
        throw Exception('Erro ao carregar personagem: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }

  // Método para buscar múltiplos personagens por IDs
  // Demonstra uso de Map e transformação de coleções
  Future<List<Character>> fetchMultipleCharacters(List<String> urls) async {
    try {
      if (urls.isEmpty) {
        return [];
      }

      // Extrair IDs das URLs
      List<int> ids = urls
          .map((url) => int.tryParse(url.split('/').last) ?? 0)
          .where((id) => id != 0)
          .toList();

      if (ids.isEmpty) {
        return [];
      }

      // Fazer requisição para múltiplos personagens
      final String url = '$baseUrl/?id=${ids.join(',')}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        // Tratar resposta como List ou Map (Null Safety)
        final List<dynamic> results = json is List ? json : [json];

        return results
            .map((data) => Character.fromJson(data as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Erro ao carregar personagens: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }
}
