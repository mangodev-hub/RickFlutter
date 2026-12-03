import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/character.dart';
import '../models/episode.dart';

class RickAndMortyApi {
  RickAndMortyApi({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://rickandmortyapi.com/api';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  /// Devuelve una página de personajes (20 por página, empezando en 1).
  Future<CharacterPage> fetchCharacters(int page) async {
    final data = await _get('$_baseUrl/character?page=$page') as Map<String, dynamic>;
    final info = data['info'] as Map<String, dynamic>;
    final results = (data['results'] as List).cast<Map<String, dynamic>>();

    return CharacterPage(
      characters: results.map(Character.fromJson).toList(),
      hasNext: info['next'] != null,
      totalCount: info['count'] as int? ?? 0,
    );
  }

  /// Trae varios episodios en una sola petición.
  Future<Map<int, Episode>> fetchEpisodes(Iterable<int> ids) async {
    final unique = ids.toSet();
    if (unique.isEmpty) return {};

    final data = await _get('$_baseUrl/episode/${unique.join(',')}');
    // Con un solo id la API devuelve un objeto en lugar de una lista.
    final list = data is List ? data : [data];

    return {
      for (final json in list.cast<Map<String, dynamic>>())
        json['id'] as int: Episode.fromJson(json),
    };
  }

  Future<dynamic> _get(String url) async {
    final response = await _client.get(Uri.parse(url)).timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiException('El servidor respondió con el código ${response.statusCode}.');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
