import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/pokemon.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  Future<List<Pokemon>> fetchPokemon() async {
    try {
      final response = await http
          .get(Uri.parse('https://pokeapi.co/api/v2/pokemon?limit=20'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException(_statusCodeMessage(response.statusCode));
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>;
      final List<Pokemon> pokemonList = [];

      for (final item in results) {
        final detailResponse = await http
            .get(Uri.parse(item['url'] as String))
            .timeout(const Duration(seconds: 15));

        if (detailResponse.statusCode != 200) {
          throw ApiException(_statusCodeMessage(detailResponse.statusCode));
        }

        final detailData = json.decode(detailResponse.body) as Map<String, dynamic>;

        String description = '';
        try {
          final speciesUrl = detailData['species']['url'] as String;
          final speciesResponse = await http
              .get(Uri.parse(speciesUrl))
              .timeout(const Duration(seconds: 15));

          if (speciesResponse.statusCode == 200) {
            final speciesData = json.decode(speciesResponse.body) as Map<String, dynamic>;
            final entries = speciesData['flavor_text_entries'] as List<dynamic>;
            final englishEntry = entries.cast<Map<String, dynamic>>().firstWhere(
              (e) => e['language']?['name'] == 'en',
              orElse: () => <String, dynamic>{},
            );

            if (englishEntry.isNotEmpty) {
              description = (englishEntry['flavor_text'] as String)
                  .replaceAll('\n', ' ')
                  .replaceAll('\f', ' ');
            }
          }
        } catch (_) {
          // Keep loading cards even if species/description fails.
        }

        pokemonList.add(Pokemon.fromJson(detailData, description: description));
      }

      return pokemonList;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Khong co ket noi Internet. Vui long kiem tra mang va thu lai.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Ket noi qua lau. Vui long thu lai sau it phut.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Khong the ket noi den may chu Pokemon. Vui long thu lai.',
      );
    } on FormatException {
      throw const ApiException(
        'Du lieu tra ve khong hop le. Vui long thu lai sau.',
      );
    } catch (_) {
      throw const ApiException(
        'Da co loi xay ra khi tai du lieu Pokemon. Vui long thu lai.',
      );
    }
  }
}

String _statusCodeMessage(int statusCode) {
  if (statusCode >= 500) {
    return 'May chu dang bao tri hoac qua tai (HTTP $statusCode). Vui long thu lai sau.';
  }
  if (statusCode >= 400) {
    return 'Yeu cau khong hop le (HTTP $statusCode). Vui long thu lai.';
  }
  return 'Khong the tai du lieu Pokemon (HTTP $statusCode).';
}
