import 'package:flutter/material.dart';

class Weather {
  final String city;
  final String country;
  final double temperature;
  final int humidity;
  final double windSpeed;
  final double pressure;
  final int weatherCode;
  final List<ForecastDay> forecast;

  Weather({
    required this.city,
    required this.country,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
    required this.forecast,
  });

  factory Weather.fromJson(
      Map<String, dynamic> json, String city, String country) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final dates = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final highs = daily['temperature_2m_max'] as List;
    final lows = daily['temperature_2m_min'] as List;

    return Weather(
      city: city,
      country: country,
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      pressure: (current['pressure_msl'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      forecast: List.generate(
        dates.length,
        (i) => ForecastDay(
          date: dates[i].toString(),
          code: (codes[i] as num).toInt(),
          high: (highs[i] as num).toDouble(),
          low: (lows[i] as num).toDouble(),
        ),
      ),
    );
  }
}

class ForecastDay {
  final String date;
  final int code;
  final double high;
  final double low;

  ForecastDay({
    required this.date,
    required this.code,
    required this.high,
    required this.low,
  });
}

String weatherDescription(int code) {
  if (code == 0) return 'Ясно';
  if (code == 1 || code == 2) return 'Переменная облачность';
  if (code == 3) return 'Облачно';
  if (code >= 45 && code <= 48) return 'Туман';
  if (code >= 51 && code <= 67) return 'Дождь';
  if (code >= 71 && code <= 77) return 'Снег';
  if (code >= 80 && code <= 82) return 'Ливень';
  if (code >= 85 && code <= 86) return 'Снегопад';
  if (code >= 95) return 'Гроза';
  return 'Неизвестно';
}

IconData weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny_rounded;
  if (code <= 3) return Icons.cloud_rounded;
  if (code >= 45 && code <= 48) return Icons.foggy;
  if (code >= 51 && code <= 82) return Icons.water_drop_rounded;
  if (code >= 71 && code <= 86) return Icons.ac_unit_rounded;
  if (code >= 95) return Icons.flash_on_rounded;
  return Icons.cloud;
}