import 'package:flutter/material.dart';

import 'city_suggestion.dart';
import 'favorites_storage.dart';
import 'weather.dart';
import 'weather_repository.dart';
import 'weather_search.dart';

class WeatherState extends ChangeNotifier {
  final WeatherRepository repository;
  final _favoritesStorage = const FavoritesStorage();

  final WeatherSearch _forecastSearch;

  Weather? get weather => _forecastSearch.weather;
  set weather(Weather? value) => _forecastSearch.weather = value;
  bool get isLoading => _forecastSearch.isLoading;
  String? get error => _forecastSearch.error;
  String get cityName => _forecastSearch.cityName;

  List<String> favorites = [];
  List<CitySuggestion> suggestions = [];
  int _suggestionRequestId = 0;

  WeatherState(this.repository) : _forecastSearch = WeatherSearch(repository);

  Future<void> loadFavorites() async {
    favorites = await _favoritesStorage.load();
    notifyListeners();
  }

  Future<void> search(String city) =>
      _forecastSearch.search(city, onChanged: notifyListeners);

  Future<void> getSuggestions(String city) async {
    if (city.trim().length < 2) {
      clearSuggestions();
      return;
    }

    final requestId = ++_suggestionRequestId;
    List<CitySuggestion> result;
    try {
      result = await repository.suggestCities(city);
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

    await _favoritesStorage.save(favorites);

    notifyListeners();
  }

  bool get isFavorite {
    return weather != null && favorites.contains(weather!.city);
  }
}
