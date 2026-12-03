class Episode {
  const Episode({
    required this.id,
    required this.name,
    required this.code,
    required this.airDate,
  });

  final int id;
  final String? name;

  /// Código de la API, p. ej. "S01E01".
  final String? code;

  /// Fecha de emisión en inglés, p. ej. "December 2, 2013".
  final String? airDate;

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'] as int,
      name: json['name'] as String?,
      code: json['episode'] as String?,
      airDate: json['air_date'] as String?,
    );
  }
}
