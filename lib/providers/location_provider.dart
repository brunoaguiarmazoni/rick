// Provider para gerenciar estado dos locais
import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import 'loading_state.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  List<Location> _locations = [];
  List<Location> get locations => _locations;

  LoadingState _loadingState = LoadingState.initial;
  LoadingState get loadingState => _loadingState;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool _hasMorePages = true;
  bool get hasMorePages => _hasMorePages;

  // Método para buscar locais
  Future<void> fetchLocations({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        _loadingState = LoadingState.loading;
        _currentPage = 1;
        _locations = [];
      } else {
        _currentPage++;
      }

      notifyListeners();

      final newLocations = await _locationService.fetchLocations(_currentPage);

      if (newLocations.isEmpty) {
        _hasMorePages = false;
      }

      _locations.addAll(newLocations);
      _loadingState = LoadingState.success;
      _errorMessage = '';
    } catch (e) {
      _loadingState = LoadingState.error;
      _errorMessage = e.toString();
      _hasMorePages = false;
    }

    notifyListeners();
  }

  // Método para buscar detalhes de um local
  Future<Location?> fetchLocationById(int id) async {
    try {
      return await _locationService.fetchLocationById(id);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  void reset() {
    _locations = [];
    _currentPage = 1;
    _loadingState = LoadingState.initial;
    _errorMessage = '';
    _hasMorePages = true;
    notifyListeners();
  }
}
