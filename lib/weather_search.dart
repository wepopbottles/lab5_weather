import 'weather.dart';
import 'weather_repository.dart';

class WeatherSearch {
  WeatherSearch(this._repository);

  final WeatherRepository _repository;

  Weather? weather;
  bool isLoading = false;
  String? error;
  String cityName = 'Москва';

  Future<void> search(String city, {required void Function() onChanged}) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      error = 'Введите название города.';
      onChanged();
      return;
    }

    isLoading = true;
    error = null;
    onChanged();

    try {
      final result = await _repository.getWeather(trimmed);
      weather = result;
      cityName = result.city;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    isLoading = false;
    onChanged();
  }
}
