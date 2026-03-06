import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../widgets/pokemon_card.dart';

class FavoritesScreen extends StatelessWidget {
  final List<Pokemon> favorites;
  final Set<String> favoriteNames;
  final ValueChanged<String> onToggleFavorite;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.favoriteNames,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokémon yêu thích')),
      body: favorites.isEmpty
          ? const Center(
              child: Text(
                'Bạn chưa đánh dấu Pokémon nào.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final pokemon = favorites[index];
                return PokemonCard(
                  pokemon: pokemon,
                  isFavorite: favoriteNames.contains(pokemon.name),
                  onFavoriteToggle: () => onToggleFavorite(pokemon.name),
                );
              },
            ),
    );
  }
}
