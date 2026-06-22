// Modelo de Personagem baseado na API Rick and Morty
// Demonstra conhecimento de Classes, POO e manipulação de dados JSON

class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String origin;
  final String location;
  final String image;
  bool isFavorite;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.origin,
    required this.location,
    required this.image,
    this.isFavorite = false,
  });

  // Factory constructor para desserializar JSON
  // Conceito de POO - Construtor nomeado
  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Desconhecido',
      status: json['status'] ?? 'Desconhecido',
      species: json['species'] ?? 'Desconhecido',
      gender: json['gender'] ?? 'Desconhecido',
      origin: json['origin']['name'] ?? 'Desconhecido',
      location: json['location']['name'] ?? 'Desconhecido',
      image: json['image'] ?? '',
    );
  }

  // Método para converter o objeto para Map (para JSON)
  // Conceito de POO - Métodos
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'gender': gender,
      'origin': origin,
      'location': location,
      'image': image,
      'isFavorite': isFavorite,
    };
  }
}
