// Arquivo Principal do Aplicativo
// Demonstra conhecimento de gerenciamento de estado com Provider e navegação

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/index.dart';
import 'providers/index.dart';
import 'screens/index.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CharacterProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: MaterialApp(
        title: 'Guia Rick and Morty',
        theme: ThemeData(primarySwatch: Colors.deepPurple, useMaterial3: true),
        home: const HomeScreen(),
        routes: {
          '/characters': (context) => const CharactersScreen(),
          '/character-details': (context) {
            final characterId =
                ModalRoute.of(context)?.settings.arguments as int;
            return CharacterDetailsScreen(characterId: characterId);
          },
          '/favorites': (context) => const FavoritesScreen(),
          '/locations': (context) => const LocationsScreen(),
          '/location-residents': (context) {
            final location =
                ModalRoute.of(context)?.settings.arguments as Location;
            return LocationResidentsScreen(location: location);
          },
        },
      ),
    );
  }
}
