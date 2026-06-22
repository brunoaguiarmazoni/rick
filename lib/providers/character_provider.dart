// Provider para gerenciar estado dos personagens
// Demonstra conhecimento de gerenciamento de estado e Provider

import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import 'loading_state.dart';

// ChangeNotifier para gerenciar personagens e seu estado
class CharacterProvider extends ChangeNotifier {
  final CharacterService _characterService = CharacterService();
  final FavoritesService _favoritesService = FavoritesService();

  // Lista de personagens carregados
  List<Character> _characters = [];
  List<Character> get characters => _characters;

  // Estado de carregamento
  LoadingState _loadingState = LoadingState.initial;
  LoadingState get loadingState => _loadingState;

  // Página atual para paginação
  int _currentPage = 1;
  int get currentPage => _currentPage;

  // Mensagem de erro
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Indica se há mais páginas
  bool _hasMorePages = true;
  bool get hasMorePages => _hasMorePages;

  // Método para buscar personagens
  Future<void> fetchCharacters({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        _loadingState = LoadingState.loading;
        _currentPage = 1;
        _characters = [];
      } else {
        _currentPage++;
      }

      notifyListeners();

      // Buscar dados da API
      final newCharacters = await _characterService.fetchCharacters(
        _currentPage,
      );

      // Atualizar status de favoritos
      for (var character in newCharacters) {
        final isFav = await _favoritesService.isFavorite(character.id);
        character.isFavorite = isFav;
      }

      if (newCharacters.isEmpty) {
        _hasMorePages = false;
      }

      _characters.addAll(newCharacters);
      _loadingState = LoadingState.success;
      _errorMessage = '';
    } catch (e) {
      _loadingState = LoadingState.error;
      _errorMessage = e.toString();
      _hasMorePages = false;
    }

    notifyListeners();
  }

  // Método para buscar detalhes de um personagem
  Future<Character?> fetchCharacterById(int id) async {
    try {
      final character = await _characterService.fetchCharacterById(id);
      final isFav = await _favoritesService.isFavorite(id);
      character.isFavorite = isFav;
      return character;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  // Método para gerenciar favoritos
  Future<void> toggleFavorite(Character character) async {
    try {
      if (character.isFavorite) {
        await _favoritesService.removeFavorite(character.id);
      } else {
        await _favoritesService.addFavorite(character.id);
      }

      character.isFavorite = !character.isFavorite;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  // Método para resetar o estado
  void reset() {
    _characters = [];
    _currentPage = 1;
    _loadingState = LoadingState.initial;
    _errorMessage = '';
    _hasMorePages = true;
    notifyListeners();
  }
}
