import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_info.dart';

/// Exception thrown when fetching or parsing weather or location data fails.
class WeatherFetchException implements Exception {
  const WeatherFetchException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches current weather and location search data from Open-Meteo APIs.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  static const String defaultErrorMessage =
      '날씨 정보를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.';
  static const String locationSearchErrorMessage =
      '지역 검색 결과를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.';

  final http.Client _client;

  Future<WeatherInfo> fetchCurrentWeather(CityLocation city) async {
    final Uri uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m',
      'timezone': 'auto',
    });

    try {
      final http.Response response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200 || response.body.trim().isEmpty) {
        throw const WeatherFetchException(defaultErrorMessage);
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherFetchException(defaultErrorMessage);
      }

      final Object? currentObj = decoded['current'];
      if (currentObj is! Map<String, dynamic> || currentObj.isEmpty) {
        throw const WeatherFetchException(defaultErrorMessage);
      }

      final double? temperature = _toDouble(currentObj['temperature_2m']);
      if (temperature == null || !temperature.isFinite) {
        throw const WeatherFetchException(defaultErrorMessage);
      }

      final double? apparentTemp =
          _toDouble(currentObj['apparent_temperature']);
      final int? humidity = _toInt(currentObj['relative_humidity_2m']);
      final double? windSpeed = _toDouble(currentObj['wind_speed_10m']);
      final int? weatherCode = _toInt(currentObj['weather_code']);

      return WeatherInfo(
        cityName: city.name,
        regionLabel: city.regionLabel,
        temperatureCelsius: temperature,
        apparentTemperatureCelsius:
            apparentTemp != null && apparentTemp.isFinite ? apparentTemp : null,
        humidityPercent: humidity,
        windSpeedKmh:
            windSpeed != null && windSpeed.isFinite ? windSpeed : null,
        condition: WeatherCondition.fromWmoCode(weatherCode),
        updatedAt: DateTime.now(),
      );
    } on WeatherFetchException {
      rethrow;
    } on TimeoutException {
      throw const WeatherFetchException(defaultErrorMessage);
    } on FormatException {
      throw const WeatherFetchException(defaultErrorMessage);
    } catch (_) {
      throw const WeatherFetchException(defaultErrorMessage);
    }
  }

  /// Searches cities/regions by name using Open-Meteo's geocoding endpoint.
  Future<List<CityLocation>> searchLocations(String query) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final List<String> queries = [trimmed];
    if (_shouldTryKoreanCitySuffix(trimmed)) {
      queries.add('$trimmed시');
    }

    final List<Future<List<_GeocodingCandidate>>> futures = queries
        .map((q) => _fetchGeocodingCandidates(q))
        .toList(growable: false);

    final List<_GeocodingCandidate> combined = [];
    WeatherFetchException? firstError;

    for (final Future<List<_GeocodingCandidate>> future in futures) {
      try {
        combined.addAll(await future);
      } on WeatherFetchException catch (e) {
        firstError ??= e;
      }
    }

    if (combined.isEmpty && firstError != null) {
      throw firstError;
    }

    combined.sort((a, b) => b.population.compareTo(a.population));

    final List<CityLocation> unique = [];
    for (final _GeocodingCandidate candidate in combined) {
      final bool duplicate =
          unique.any((existing) => existing.samePlaceAs(candidate.location));
      if (!duplicate) {
        unique.add(candidate.location);
      }
      if (unique.length >= 8) break;
    }

    return unique;
  }

  Future<List<_GeocodingCandidate>> _fetchGeocodingCandidates(
    String query,
  ) async {
    final Uri uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '8',
      'language': 'ko',
      'format': 'json',
    });

    try {
      final http.Response response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200 || response.body.trim().isEmpty) {
        throw const WeatherFetchException(locationSearchErrorMessage);
      }

      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherFetchException(locationSearchErrorMessage);
      }

      final Object? resultsObj = decoded['results'];
      if (resultsObj == null) {
        return const [];
      }
      if (resultsObj is! List) {
        throw const WeatherFetchException(locationSearchErrorMessage);
      }

      final List<_GeocodingCandidate> parsed = [];
      for (final Object? item in resultsObj) {
        if (item is! Map<String, dynamic>) continue;
        final String? name = item['name'] is String
            ? (item['name'] as String).trim()
            : null;
        final double? lat = _toDouble(item['latitude']);
        final double? lon = _toDouble(item['longitude']);
        if (name == null ||
            name.isEmpty ||
            lat == null ||
            !lat.isFinite ||
            lon == null ||
            !lon.isFinite) {
          continue;
        }

        final String? regionLabel = _buildRegionLabel(item);
        final int population = _toInt(item['population']) ?? 0;

        parsed.add(
          _GeocodingCandidate(
            location: CityLocation(
              name: name,
              latitude: lat,
              longitude: lon,
              regionLabel: regionLabel,
            ),
            population: population,
          ),
        );
      }

      return parsed;
    } on WeatherFetchException {
      rethrow;
    } on TimeoutException {
      throw const WeatherFetchException(locationSearchErrorMessage);
    } on FormatException {
      throw const WeatherFetchException(locationSearchErrorMessage);
    } catch (_) {
      throw const WeatherFetchException(locationSearchErrorMessage);
    }
  }

  static bool _shouldTryKoreanCitySuffix(String query) {
    final bool hasHangul = RegExp(r'[가-힣]').hasMatch(query);
    if (!hasHangul) return false;
    const List<String> suffixes = ['시', '군', '구', '동', '읍', '면'];
    return !suffixes.any(query.endsWith);
  }

  static String? _buildRegionLabel(Map<String, dynamic> item) {
    final List<String> parts = [];
    for (final String key in ['admin1', 'admin2', 'country']) {
      final Object? raw = item[key];
      if (raw is String) {
        final String trimmed = raw.trim();
        if (trimmed.isNotEmpty && !parts.contains(trimmed)) {
          parts.add(trimmed);
        }
      }
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class _GeocodingCandidate {
  const _GeocodingCandidate({
    required this.location,
    required this.population,
  });

  final CityLocation location;
  final int population;
}
