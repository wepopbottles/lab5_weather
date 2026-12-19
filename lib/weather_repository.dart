import 'city_suggestion.dart';
import 'weather.dart';
import 'weather_api_client.dart';

class WeatherRepository {
  final WeatherApiClient apiClient;

  WeatherRepository(this.apiClient);

  Future<List<CitySuggestion>> suggestCities(String cityName) {
    return apiClient.suggestCities(cityName);
  }

  Future<Weather> getWeather(String cityName) async {
    final place = await apiClient.findCity(cityName);

    final latitude = (place['latitude'] as num).toDouble();
    final longitude = (place['longitude'] as num).toDouble();

    final data = await apiClient.getForecast(latitude, longitude);

    return Weather.fromJson(
      data,
      place['name'] as String,
      (place['country'] ?? '').toString(),
    );
  }
}
