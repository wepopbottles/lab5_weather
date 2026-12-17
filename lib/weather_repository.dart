import 'weather_api_client.dart';
import 'weather.dart';

class WeatherRepository {
  final WeatherApiClient apiClient;

  WeatherRepository(this.apiClient);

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