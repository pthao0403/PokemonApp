import 'package:flutter/material.dart';

import '../models/pokemon.dart';
import '../screens/favorites_screen.dart';
import '../services/api_service.dart';
import '../widgets/pokemon_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Pokemon>> pokemonFuture;

  String searchQuery = '';
  final Set<String> favoriteNames = {};
  List<Pokemon> allPokemon = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    pokemonFuture = apiService.fetchPokemon().then((pokemonList) {
      setState(() {
        allPokemon = pokemonList;
      });
      return pokemonList;
    });
  }

  void _toggleFavorite(String name) {
    setState(() {
      if (favoriteNames.contains(name)) {
        favoriteNames.remove(name);
      } else {
        favoriteNames.add(name);
      }
    });
  }

  List<Pokemon> _applyFilters(List<Pokemon> list) {
    final query = searchQuery.trim().toLowerCase();
    return list.where((pokemon) {
      return query.isEmpty || pokemon.name.toLowerCase().contains(query);
    }).toList();
  }

  String _errorMessage(Object? error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Khong the tai du lieu Pokemon. Vui long thu lai.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TH3 - Hoang Phuong Thao - 2351160553'),
        actions: [
          IconButton(
            icon: Icon(
              favoriteNames.isNotEmpty ? Icons.favorite : Icons.favorite_border,
              color: favoriteNames.isNotEmpty ? Colors.redAccent : null,
            ),
            onPressed: () {
              final favoriteList = allPokemon
                  .where((pokemon) => favoriteNames.contains(pokemon.name))
                  .toList();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(
                    favorites: favoriteList,
                    favoriteNames: favoriteNames,
                    onToggleFavorite: _toggleFavorite,
                  ),
                ),
              );
            },
            tooltip: 'Danh sach yeu thich',
          ),
        ],
      ),
      body: FutureBuilder<List<Pokemon>>(
        future: pokemonFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage(snapshot.error),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        setState(loadData);
                      },
                      child: const Text('Thu lai'),
                    ),
                  ],
                ),
              ),
            );
          }

          final pokemonList = snapshot.data!;
          final filteredList = _applyFilters(pokemonList);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Tim Pokemon...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface.withAlpha(26),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: filteredList.isEmpty
                    ? const Center(
                        child: Text(
                          'Khong tim thay Pokemon phu hop.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final pokemon = filteredList[index];
                          return PokemonCard(
                            pokemon: pokemon,
                            isFavorite: favoriteNames.contains(pokemon.name),
                            onFavoriteToggle: () => _toggleFavorite(pokemon.name),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primary.withAlpha(24),
            Theme.of(context).colorScheme.surface,
          ],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PokeballLoader(),
            SizedBox(height: 14),
            Text(
              'Dang tai du lieu Pokemon...',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PokeballLoader extends StatelessWidget {
  const _PokeballLoader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CircularProgressIndicator(
              strokeWidth: 5,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Icon(
            Icons.catching_pokemon,
            size: 36,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
