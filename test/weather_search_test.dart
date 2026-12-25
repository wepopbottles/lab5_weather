import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/weather.dart';
import 'package:weather_app/weather_api_client.dart';
import 'package:weather_app/weather_repository.dart';
import 'package:weather_app/weather_state.dart';

class _RepositoryMock extends WeatherRepository {
  _RepositoryMock() : super(WeatherApiClient());

  final calls = <String>[];
  late Future<Weather> Function(String) response;

  @override
  Future<Weather> getWeather(String cityName) {
    calls.add(cityName);
    return response(cityName);
  }
}

Weather _forecast(String city) => Weather(
  city: city,
  country: '',
  temperature: 10,
  humidity: 50,
  windSpeed: 3,
  pressure: 1010,
  weatherCode: 0,
  forecast: [],
);

void main() {
  late _RepositoryMock repository;
  late WeatherState state;
  final kazan = _forecast('Казань');

  setUp(() {
    repository = _RepositoryMock()..response = ((_) async => kazan);
    state = WeatherState(repository);
  });
  tearDown(() => state.dispose());

  test(
    'empty input reports validation without calling the repository',
    () async {
      await state.search('');

      expect(repository.calls, isEmpty);
      expect(state.error, 'Введите название города.');
      expect(state.isLoading, isFalse);
    },
  );

  test(
    'whitespace input makes no request and preserves the prior forecast',
    () async {
      await state.search('Казань');
      repository.calls.clear();

      await state.search('  \t\n ');

      expect(repository.calls, isEmpty);
      expect(state.weather, same(kazan));
      expect(state.cityName, 'Казань');
      expect(state.error, 'Введите название города.');
    },
  );

  test(
    'search trims the input and publishes the canonical city from one response',
    () async {
      await state.search('  казань  ');

      expect(repository.calls, ['казань']);
      expect(state.weather, same(kazan));
      expect(state.cityName, kazan.city);
      expect(state.error, isNull);
    },
  );

  test(
    'one pending request publishes loading and one completion notification',
    () async {
      final pendingResponse = Completer<Weather>();
      repository.response = (_) => pendingResponse.future;
      final loadingStates = <bool>[];
      state.addListener(() => loadingStates.add(state.isLoading));

      final pending = state.search('Казань');
      expect(repository.calls, ['Казань']);
      expect(loadingStates, [true]);
      expect(state.weather, isNull);

      pendingResponse.complete(kazan);
      await pending;

      expect(repository.calls, ['Казань']);
      expect(loadingStates, [true, false]);
      expect(state.weather, same(kazan));
    },
  );

  test('first request failure is reported without a retry', () async {
    repository.response = (_) async => throw Exception('Город не найден');

    await state.search('Неизвестный город');

    expect(repository.calls, ['Неизвестный город']);
    expect(state.error, 'Город не найден');
    expect(state.weather, isNull);
    expect(state.cityName, 'Москва');
    expect(state.isLoading, isFalse);
  });

  test('failed search keeps the previous forecast after one request', () async {
    await state.search('Казань');
    repository.calls.clear();
    repository.response = (_) async => throw Exception('Нет связи');

    await state.search('Москва');

    expect(repository.calls, ['Москва']);
    expect(state.weather, same(kazan));
    expect(state.cityName, 'Казань');
    expect(state.error, 'Нет связи');
    expect(state.isLoading, isFalse);
  });

  test(
    'manual retry clears the previous error and makes one new request',
    () async {
      repository.response = (_) async => throw Exception('Нет связи');
      await state.search('Казань');
      final response = Completer<Weather>();
      repository.response = (_) => response.future;

      final retry = state.search('Казань');
      expect(state.error, isNull);
      expect(state.isLoading, isTrue);
      expect(repository.calls, ['Казань', 'Казань']);

      response.complete(kazan);
      await retry;
      expect(state.weather, same(kazan));
    },
  );

  test('overlapping searches issue exactly one request per city', () async {
    final firstResponse = Completer<Weather>();
    final secondResponse = Completer<Weather>();
    repository.response = (city) =>
        city == 'Москва' ? firstResponse.future : secondResponse.future;

    final first = state.search('Москва');
    final second = state.search('Казань');
    expect(repository.calls, ['Москва', 'Казань']);

    firstResponse.complete(_forecast('Москва'));
    await first;
    expect(state.cityName, 'Москва');
    secondResponse.complete(kazan);
    await second;

    expect(repository.calls, ['Москва', 'Казань']);
    expect(state.weather, same(kazan));
    expect(state.isLoading, isFalse);
  });
}
