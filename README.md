# Прогноз погоды

> **Лабораторная работа по дисциплине «Рефакторинг программного обеспечения»**

## Описание проекта

Flutter-приложение показывает текущую погоду и прогноз на три дня. При вводе названия города приложение предлагает подсказки. Города можно сохранять в избранном.

**Цель работы** — восстановить исходную архитектуру, выявить запахи кода и проверить поведение приложения до и после рефакторинга.

## Диаграммы классов

### Было

Диаграмма показывает все девять классов приложения из `lib/` на первом коммите `e008a65` и основные связи между ними.

```mermaid
classDiagram
    direction TB
    class WeatherApp
    class MyScrollBehavior
    class WeatherScreen
    class WeatherScreenState["_WeatherScreenState"]
    class WeatherState
    class WeatherRepository
    class WeatherApiClient
    class Weather
    class ForecastDay

    WeatherApp ..> MyScrollBehavior
    WeatherApp ..> WeatherScreen
    WeatherScreen ..> WeatherScreenState
    WeatherScreenState *-- WeatherState
    WeatherState --> WeatherRepository
    WeatherState ..> WeatherApiClient : подсказки через репозиторий
    WeatherRepository --> WeatherApiClient
    WeatherRepository ..> Weather
    WeatherState --> Weather
    Weather *-- ForecastDay
```

`main()` запускает `WeatherApp`. Экран передаёт поиск в `WeatherState`. Для прогноза состояние обращается к репозиторию, а для подсказок вызывает его API-клиент напрямую. Репозиторий преобразует ответ в `Weather` и список `ForecastDay`. Состояние читает и сохраняет избранное через `SharedPreferences`.

[Исходники диаграммы](https://github.com/wepopbottles/lab5_weather/tree/e008a65057cae8f3f92c5a523ecf7b5abb2bf061/lib)

### Стало

Диаграмма показывает все 12 классов приложения из `lib/` на коммите `9145731` ветки `final/refactored` и основные связи между ними.

```mermaid
classDiagram
    direction TB
    class WeatherApp
    class MyScrollBehavior
    class WeatherScreen
    class WeatherScreenState["_WeatherScreenState"]
    class WeatherState {
        -int _suggestionRequestId
        +clearSuggestions()
    }
    class WeatherSearch {
        +search()
    }
    class WeatherRepository
    class WeatherApiClient
    class FavoritesStorage
    class CitySuggestion
    class Weather
    class ForecastDay

    WeatherApp ..> MyScrollBehavior
    WeatherApp ..> WeatherScreen
    WeatherScreen ..> WeatherScreenState
    WeatherScreenState *-- WeatherState
    WeatherState *-- WeatherSearch : поиск прогноза
    WeatherState --> WeatherRepository : подсказки
    WeatherSearch --> WeatherRepository : запрос прогноза
    WeatherSearch --> Weather
    WeatherState --> FavoritesStorage
    WeatherState --> CitySuggestion
    WeatherState --> Weather
    WeatherRepository --> WeatherApiClient
    WeatherRepository ..> Weather
    WeatherApiClient ..> CitySuggestion
    Weather *-- ForecastDay
```

`WeatherState` делегирует поиск прогноза классу `WeatherSearch` из `weather_search.dart`. Он проверяет ввод, запрашивает прогноз через `WeatherRepository` и хранит результат, статус загрузки и ошибку. `WeatherState` запрашивает подсказки через репозиторий. Состояние применяет только ответ текущего запроса подсказок. Новый ввод, очистка поля или выбор города делают предыдущий запрос неактуальным. API-клиент преобразует подсказки в объекты `CitySuggestion`, а `FavoritesStorage` читает и сохраняет список избранного через `SharedPreferences`. Экран собирает сводку, показатели и прогноз в отдельных методах.

[Исходники итоговой системы](https://github.com/wepopbottles/lab5_weather/tree/9145731ca4261b8abe926b6c52813d4fc50295c1/lib)

## Инструкция по запуску

### Требования

- Flutter SDK с Dart 3.10 или совместимой версией Dart 3
- Устройство, эмулятор или браузер из списка `flutter devices`
- Интернет для загрузки прогноза и подсказок

### Запуск

```bash
git clone https://github.com/wepopbottles/lab5_weather.git
cd lab5_weather
flutter pub get
flutter run
```

### Проверка

```bash
flutter test
flutter analyze
```
