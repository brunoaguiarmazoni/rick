// Serviço para persistência de dados locais
// Demonstra uso de Shared Preferences para armazenar favoritos

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Classe para gerenciar persistência local de favoritos
// Conceito: Async/Await para operações assíncronas
class FavoritesService {
  static const String favoritesKey = 'favorite_characters';

  // Método para obter a instância de SharedPreferences
  Future<SharedPreferences> _getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  // Método para buscar lista de IDs de favoritos
  Future<List<int>> getFavoriteIds() async {
    final prefs = await _getPrefs();
    final String? favoritesJson = prefs.getString(favoritesKey);

    if (favoritesJson == null) {
      return [];
    }

    try {
      // Desserializar JSON de IDs favoritos
      final List<dynamic> decoded = jsonDecode(favoritesJson);
      return decoded.map((id) => id as int).toList();
    } catch (e) {
      return [];
    }
  }

  // Método para adicionar personagem aos favoritos
  Future<void> addFavorite(int characterId) async {
    final prefs = await _getPrefs();
    final List<int> currentFavorites = await getFavoriteIds();

    // Verificar se já existe
    if (!currentFavorites.contains(characterId)) {
      currentFavorites.add(characterId);
      // Serializar para JSON
      await prefs.setString(favoritesKey, jsonEncode(currentFavorites));
    }
  }

  // Método para remover personagem dos favoritos
  Future<void> removeFavorite(int characterId) async {
    final prefs = await _getPrefs();
    final List<int> currentFavorites = await getFavoriteIds();

    currentFavorites.removeWhere((id) => id == characterId);
    await prefs.setString(favoritesKey, jsonEncode(currentFavorites));
  }

  // Método para verificar se um personagem é favorito
  Future<bool> isFavorite(int characterId) async {
    final favorites = await getFavoriteIds();
    return favorites.contains(characterId);
  }

  // Método para limpar todos os favoritos
  Future<void> clearFavorites() async {
    final prefs = await _getPrefs();
    await prefs.remove(favoritesKey);
  }
}
