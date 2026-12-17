import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'city_suggestion.dart';
import 'weather.dart';
import 'weather_repository.dart';

class WeatherState extends ChangeNotifier {
  final WeatherRepository repository;

  Weather? weather;
  bool isLoading = false;
  String? error;
  String cityName = 'Москва';
  List<String> favorites = [];
  List<CitySuggestion> suggestions = [];
  int _suggestionRequestId = 0;

  WeatherState(this.repository);

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    favorites = prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> search(String city) async {
    final trimmed = city.trim();

    if (trimmed.isEmpty) {
      error = 'Введите название города.';
      notifyListeners();
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      weather = await repository.getWeather(trimmed);
      cityName = weather!.city;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> getSuggestions(String city) async {
    if (city.trim().length < 2) {
      clearSuggestions();
      return;
    }

    final requestId = ++_suggestionRequestId;
    List<CitySuggestion> result;
    try {
      result = await repository.apiClient.suggestCities(city);
    } catch (_) {
      result = [];
    }

    if (requestId != _suggestionRequestId) return;
    suggestions = result;
    notifyListeners();
  }

  void clearSuggestions() {
    _suggestionRequestId++;
    suggestions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _suggestionRequestId++;
    super.dispose();
  }

  Future<void> toggleFavorite() async {
    if (weather == null) return;

    final name = weather!.city;

    if (favorites.contains(name)) {
      favorites.remove(name);
    } else {
      favorites.add(name);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites);

    notifyListeners();
  }

  bool get isFavorite {
    return weather != null && favorites.contains(weather!.city);
  }
}
