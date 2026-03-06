class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final int height;
  final int weight;
  final List<String> types;
  final Map<String, int> stats;
  final String description;

  Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.description,
  });

  factory Pokemon.fromJson(
    Map<String, dynamic> json, {
    String description = '',
  }) {
    final types = json["types"] as List<dynamic>;
    final stats = Map<String, int>.fromEntries(
      (json["stats"] as List<dynamic>).map(
        (stat) =>
            MapEntry(stat["stat"]["name"] as String, stat["base_stat"] as int),
      ),
    );

    return Pokemon(
      id: json["id"],
      name: json["name"],
      imageUrl: json["sprites"]["front_default"],
      height: json["height"],
      weight: json["weight"],
      types: types.map((t) => t["type"]["name"] as String).toList(),
      stats: stats,
      description: description,
    );
  }
}
