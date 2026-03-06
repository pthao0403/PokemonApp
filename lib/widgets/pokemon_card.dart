import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../screens/detail_screen.dart';

const Map<String, Color> _typeColors = {
  'grass': Color(0xFF9BCC50),
  'poison': Color(0xFFB97FC9),
  'fire': Color(0xFFF57D31),
  'water': Color(0xFF4592C4),
  'bug': Color(0xFFA7B723),
  'electric': Color(0xFFF9CF30),
  'ground': Color(0xFFDEC16B),
  'fairy': Color(0xFFEE99AC),
  'fighting': Color(0xFFD56723),
  'psychic': Color(0xFFFA8581),
  'rock': Color(0xFFB69E31),
  'steel': Color(0xFF9EB7B8),
  'ice': Color(0xFF51C4E7),
  'ghost': Color(0xFF7B62A3),
  'dragon': Color(0xFF53A4CF),
  'dark': Color(0xFF707070),
  'normal': Color(0xFFA4ACAF),
};

Color _backgroundColorForPokemon(Pokemon pokemon) {
  if (pokemon.types.isNotEmpty) {
    final type = pokemon.types.first.toLowerCase();
    return _typeColors[type] ?? Colors.grey.shade200;
  }
  return Colors.grey.shade200;
}

class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const PokemonCard({
    super.key,
    required this.pokemon,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _backgroundColorForPokemon(pokemon);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(pokemon: pokemon)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              backgroundColor.withAlpha(230),
              backgroundColor.withAlpha(153),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pokemon.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: pokemon.types
                        .map(
                          (type) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(64),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              type.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Center(
                      child: Image.network(
                        pokemon.imageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: onFavoriteToggle,
                child: CircleAvatar(
                  backgroundColor: Colors.white.withAlpha(64),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.redAccent : Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
