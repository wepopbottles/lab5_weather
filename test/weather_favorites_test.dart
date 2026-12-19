import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/weather.dart';
import 'package:weather_app/weather_api_client.dart';
import 'package:weather_app/weather_repository.dart';
import 'package:weather_app/weather_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads and updates favorites using the existing storage format',
    () async {
      SharedPreferences.setMockInitialValues({
        'favorites': ['Москва', 'Калуга'],
      });
      final state = WeatherState(WeatherRepository(WeatherApiClient()));
      addTearDown(state.dispose);

      await state.loadFavorites();
      expect(state.favorites, ['Москва', 'Калуга']);

      state.weather = Weather(
        city: 'Казань',
        country: 'Россия',
        temperature: 12,
        humidity: 60,
        windSpeed: 5,
        pressure: 1012,
        weatherCode: 0,
        forecast: [],
      );
      final prefs = await SharedPreferences.getInstance();

      await state.toggleFavorite();
      expect(state.isFavorite, isTrue);
      await prefs.reload();
      expect(prefs.getStringList('favorites'), ['Москва', 'Калуга', 'Казань']);

      await state.toggleFavorite();
      expect(state.isFavorite, isFalse);
      await prefs.reload();
      expect(prefs.getStringList('favorites'), ['Москва', 'Калуга']);
    },
  );
}
