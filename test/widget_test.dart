import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokemonapi/models/character.dart';
import 'package:pokemonapi/models/episode.dart';
import 'package:pokemonapi/theme/app_theme.dart';
import 'package:pokemonapi/utils/formatters.dart';
import 'package:pokemonapi/utils/spanish.dart';
import 'package:pokemonapi/widgets/character_card.dart';

Character _character({
  String? name = 'Summer Smith',
  String? status = 'Alive',
  String? species = 'Human',
  String? type = '',
  String? gender = 'Female',
  String? origin = 'Earth (Replacement Dimension)',
  String? location = 'unknown',
  List<String> episodes = const [
    'https://rickandmortyapi.com/api/episode/6',
    'https://rickandmortyapi.com/api/episode/7',
  ],
}) {
  return Character.fromJson({
    'id': 3,
    'name': name,
    'status': status,
    'species': species,
    'type': type,
    'gender': gender,
    'origin': {'name': origin},
    'location': {'name': location},
    'image': 'https://rickandmortyapi.com/api/character/avatar/3.jpeg',
    'episode': episodes,
  });
}

const _pilot = Episode(id: 6, name: 'Rick Potion #9', code: 'S01E06', airDate: 'January 27, 2014');

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  group('orPlaceholder', () {
    test('cubre null, "null" y vacío', () {
      expect((null as String?).orPlaceholder(), '-');
      expect('null'.orPlaceholder(), '-');
      expect('   '.orPlaceholder(), '-');
      expect(' Rick '.orPlaceholder(), 'Rick');
    });
  });

  group('formatos', () {
    test('código de episodio', () {
      expect(formatEpisodeCode('S03E10'), 'T3 · E10');
      expect(formatEpisodeCode(null), '-');
    });

    test('fecha de emisión en español', () {
      expect(formatAirDate('December 2, 2013'), '2 de diciembre de 2013');
      expect(formatAirDate(''), '-');
    });

    test('números con separador español', () {
      expect(formatCount(826), '826');
      expect(formatCount(12345), '12.345');
    });
  });

  group('Character.fromJson', () {
    test('extrae los ids de episodios de las URLs', () {
      final c = _character();
      expect(c.episodeIds, [6, 7]);
      expect(c.firstEpisodeId, 6);
      expect(c.locationName, 'unknown');
    });
  });

  group('descripción en español', () {
    test('concuerda en género y traduce valores', () {
      final c = _character();
      expect(statusEs(c), 'Viva');
      expect(speciesEs(c), 'Humana');
      expect(placeEs(c.locationName), 'Desconocido');

      final description = describeCharacter(c, firstEpisode: _pilot);
      expect(description, contains('Summer Smith es una humana.'));
      expect(description, contains('Actualmente está viva.'));
      expect(description, contains('Proviene de Earth (Replacement Dimension)'));
      expect(description, contains('se desconoce su paradero actual'));
      expect(description, contains('Aparece en 2 episodios, desde «Rick Potion #9».'));
      expect(description, isNot(contains('null')));
    });

    test('datos faltantes nunca muestran "null"', () {
      final c = _character(
        name: null,
        status: null,
        species: null,
        gender: null,
        origin: 'null',
        location: '',
        episodes: const [],
      );
      final description = describeCharacter(c);
      expect(description, isNot(contains('null')));
      expect(description, contains('Su origen es un misterio'));
      expect(description, contains('No aparece en ningún episodio registrado.'));
    });
  });

  testWidgets('la tarjeta muestra nombre, ubicación, episodio y descripción', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: CharacterCard(
            character: _character(location: 'Citadel of Ricks'),
            firstEpisode: _pilot,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Summer Smith'), findsOneWidget);
    expect(find.text('Viva · Humana'), findsOneWidget);
    expect(find.text('Citadel of Ricks'), findsOneWidget);
    expect(find.text('T1 · E6 — Rick Potion #9'), findsOneWidget);
    expect(find.textContaining('Summer Smith es una humana'), findsOneWidget);
  });
}
