import 'package:flutter/material.dart';

import 'city_suggestion.dart';
import 'favorites_storage.dart';
import 'weather.dart';
import 'weather_repository.dart';

class WeatherState extends ChangeNotifier {
  final WeatherRepository repository;
  final _favoritesStorage = const FavoritesStorage();

  Weather? weather;
  bool isLoading = false;
  String? error;
  String cityName = 'Москва';
  List<String> favorites = [];
  List<CitySuggestion> suggestions = [];

  WeatherState(this.repository);

  Future<void> loadFavorites() async {
    favorites = await _favoritesStorage.load();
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
      suggestions = [];
      notifyListeners();
      return;
    }

    try {
      suggestions = await repository.suggestCities(city);
    } catch (e) {
      suggestions = [];
    }

    notifyListeners();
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
