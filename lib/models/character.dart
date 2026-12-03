class Character {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.originName,
    required this.locationName,
    required this.image,
    required this.episodeIds,
  });

  final int id;
  final String? name;
  final String? status;
  final String? species;
  final String? type;
  final String? gender;
  final String? originName;
  final String? locationName;
  final String? image;

  /// Ids de los episodios en los que aparece, en orden de emisión.
  final List<int> episodeIds;

  int? get firstEpisodeId => episodeIds.isEmpty ? null : episodeIds.first;

  factory Character.fromJson(Map<String, dynamic> json) {
    final episodes = (json['episode'] as List? ?? const [])
        .map((url) => int.tryParse(url.toString().split('/').last))
        .whereType<int>()
        .toList();

    return Character(
      id: json['id'] as int,
      name: json['name'] as String?,
      status: json['status'] as String?,
      species: json['species'] as String?,
      type: json['type'] as String?,
      gender: json['gender'] as String?,
      originName: (json['origin'] as Map?)?['name'] as String?,
      locationName: (json['location'] as Map?)?['name'] as String?,
      image: json['image'] as String?,
      episodeIds: episodes,
    );
  }
}

class CharacterPage {
  const CharacterPage({
    required this.characters,
    required this.hasNext,
    required this.totalCount,
  });

  final List<Character> characters;
  final bool hasNext;
  final int totalCount;
}
