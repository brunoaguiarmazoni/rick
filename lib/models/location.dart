// Modelo de Local/Localização
// Demonstra conhecimento de Classes e POO

class Location {
  final int id;
  final String name;
  final String type;
  final String dimension;
  final List<String> residents;

  Location({
    required this.id,
    required this.name,
    required this.type,
    required this.dimension,
    required this.residents,
  });

  // Factory constructor para desserializar JSON
  factory Location.fromJson(Map<String, dynamic> json) {
    // Manipulação de listas - Conceito de Coleções
    List<String> residentes = [];
    if (json['residents'] != null && json['residents'] is List) {
      residentes = List<String>.from(json['residents'] as List);
    }

    return Location(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Desconhecido',
      type: json['type'] ?? 'Desconhecido',
      dimension: json['dimension'] ?? 'Desconhecido',
      residents: residentes,
    );
  }

  // Método para converter para Map (para persistência)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'dimension': dimension,
      'residents': residents,
    };
  }
}
