import '../models/character.dart';
import '../models/episode.dart';
import 'formatters.dart';

/// Traducciones al español de los valores que devuelve la API
/// y descripción generada para cada personaje.

enum _Gender { female, male, neutral }

_Gender _genderOf(Character c) => switch (c.gender?.toLowerCase()) {
      'female' => _Gender.female,
      'male' => _Gender.male,
      _ => _Gender.neutral,
    };

String _byGender(Character c, {required String male, required String female, String? neutral}) =>
    switch (_genderOf(c)) {
      _Gender.female => female,
      _Gender.male => male,
      _Gender.neutral => neutral ?? male,
    };

bool _isUnknown(String? value) => !value.isUsable || value!.trim().toLowerCase() == 'unknown';

enum LifeStatus { alive, dead, unknown }

LifeStatus lifeStatusOf(Character c) => switch (c.status?.toLowerCase()) {
      'alive' => LifeStatus.alive,
      'dead' => LifeStatus.dead,
      _ => LifeStatus.unknown,
    };

String statusEs(Character c) => switch (lifeStatusOf(c)) {
      LifeStatus.alive => _byGender(c, male: 'Vivo', female: 'Viva', neutral: 'Con vida'),
      LifeStatus.dead => _byGender(c, male: 'Muerto', female: 'Muerta', neutral: 'Sin vida'),
      LifeStatus.unknown => 'Estado desconocido',
    };

String genderEs(Character c) => switch (c.gender?.toLowerCase()) {
      'female' => 'Femenino',
      'male' => 'Masculino',
      'genderless' => 'Sin género',
      _ => 'Género desconocido',
    };

/// Especie sin artículo, en mayúscula inicial (para etiquetas).
String speciesEs(Character c) {
  final noun = _speciesNoun(c).noun;
  return noun[0].toUpperCase() + noun.substring(1);
}

String placeEs(String? place) => _isUnknown(place) ? 'Desconocido' : place!.trim();

({String article, String noun}) _speciesNoun(Character c) {
  final un = _byGender(c, male: 'un', female: 'una');
  return switch (c.species?.toLowerCase()) {
    'human' => (article: un, noun: _byGender(c, male: 'humano', female: 'humana')),
    'alien' => (article: un, noun: 'alienígena'),
    'humanoid' => (article: un, noun: 'humanoide'),
    'robot' => (article: 'un', noun: 'robot'),
    'animal' => (article: 'un', noun: 'animal'),
    'cronenberg' => (article: 'un', noun: 'cronenberg'),
    'mythological creature' => (article: 'una', noun: 'criatura mitológica'),
    'poopybutthole' => (article: 'un', noun: 'poopybutthole'),
    'disease' => (article: 'una', noun: 'enfermedad'),
    _ when _isUnknown(c.species) => (article: 'un', noun: 'ser de especie desconocida'),
    _ => (article: 'un', noun: c.species!.trim().toLowerCase()),
  };
}

/// Descripción en español construida con los datos del personaje.
String describeCharacter(Character c, {Episode? firstEpisode}) {
  final name = c.name.orPlaceholder('Este personaje');
  final species = _speciesNoun(c);
  final subtype = c.type.isUsable ? ' (${c.type!.trim()})' : '';

  final status = switch (lifeStatusOf(c)) {
    LifeStatus.alive =>
      'Actualmente está ${_byGender(c, male: 'vivo', female: 'viva', neutral: 'con vida')}.',
    LifeStatus.dead =>
      'Lamentablemente, está ${_byGender(c, male: 'muerto', female: 'muerta', neutral: 'sin vida')}.',
    LifeStatus.unknown => 'No se sabe si sigue con vida.',
  };

  final origin = _isUnknown(c.originName)
      ? 'Su origen es un misterio'
      : 'Proviene de ${c.originName!.trim()}';

  final location = _isUnknown(c.locationName)
      ? 'se desconoce su paradero actual'
      : 'su última ubicación conocida es ${c.locationName!.trim()}';

  final count = c.episodeIds.length;
  final String episodes;
  if (count == 0) {
    episodes = 'No aparece en ningún episodio registrado.';
  } else {
    final noun = count == 1 ? 'episodio' : 'episodios';
    final since = firstEpisode != null && firstEpisode.name.isUsable
        ? ', desde «${firstEpisode.name!.trim()}»'
        : '';
    episodes = 'Aparece en ${formatCount(count)} $noun$since.';
  }

  return '$name es ${species.article} ${species.noun}$subtype. $status $origin y $location. $episodes';
}
