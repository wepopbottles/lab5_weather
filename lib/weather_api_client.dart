import 'dart:convert';
import 'package:http/http.dart' as http;

import 'city_suggestion.dart';

class WeatherApiClient {
  Future<http.Response> _getWithTimeout(Uri uri) {
    return http.get(uri).timeout(const Duration(seconds: 10));
  }

  Future<Map<String, dynamic>> findCity(String name) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '1',
      'language': 'ru',
      'format': 'json',
    });

    final response = await _getWithTimeout(uri);

    if (response.statusCode != 200) {
      throw Exception('Не удалось найти город. Код: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List?;

    if (results == null || results.isEmpty) {
      throw Exception('Город не найден. Проверьте название.');
    }

    return results.first as Map<String, dynamic>;
  }

  Future<List<CitySuggestion>> suggestCities(String name) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '5',
      'language': 'ru',
      'format': 'json',
    });

    final response = await _getWithTimeout(uri);

    if (response.statusCode != 200) {
      throw Exception('Ошибка поиска городов');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List?;

    if (results == null) {
      return [];
    }

    return results
        .cast<Map<String, dynamic>>()
        .map(CitySuggestion.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> getForecast(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,pressure_msl',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_days': '3',
      'timezone': 'auto',
    });

    final response = await _getWithTimeout(uri);

    if (response.statusCode != 200) {
      throw Exception('Ошибка погодного сервера. Код: ${response.statusCode}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
