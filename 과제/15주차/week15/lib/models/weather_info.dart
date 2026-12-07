import 'package:material_ui/material_ui.dart';

/// Supported weather conditions mapped from WMO weather codes.
enum WeatherCondition {
  clear(label: '맑음', icon: Icons.wb_sunny_rounded),
  partlyCloudy(label: '구름 조금', icon: Icons.wb_cloudy_rounded),
  cloudy(label: '흐림', icon: Icons.cloud_rounded),
  fog(label: '안개', icon: Icons.foggy),
  rain(label: '비', icon: Icons.umbrella_rounded),
  snow(label: '눈', icon: Icons.ac_unit_rounded),
  thunderstorm(label: '천둥번개', icon: Icons.thunderstorm_rounded);

  const WeatherCondition({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  /// Maps Open-Meteo WMO weather interpretation codes to [WeatherCondition].
  static WeatherCondition fromWmoCode(int? code) {
    if (code == null) return WeatherCondition.partlyCloudy;
    if (code == 0) return WeatherCondition.clear;
    if (code == 1 || code == 2) return WeatherCondition.partlyCloudy;
    if (code == 3) return WeatherCondition.cloudy;
    if (code == 45 || code == 48) return WeatherCondition.fog;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return WeatherCondition.rain;
    }
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) {
      return WeatherCondition.snow;
    }
    if (code >= 95 && code <= 99) {
      return WeatherCondition.thunderstorm;
    }
    return WeatherCondition.partlyCloudy;
  }
}

/// Represents a selectable city with geographic coordinates.
class CityLocation {
  const CityLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.regionLabel,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? regionLabel;

  static const List<CityLocation> koreanCities = [
    CityLocation(
      name: '서울',
      latitude: 37.5665,
      longitude: 126.9780,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '부산',
      latitude: 35.1796,
      longitude: 129.0756,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '인천',
      latitude: 37.4563,
      longitude: 126.7052,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '대구',
      latitude: 35.8714,
      longitude: 128.6014,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '대전',
      latitude: 36.3504,
      longitude: 127.3845,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '광주',
      latitude: 35.1595,
      longitude: 126.8526,
      regionLabel: '대한민국',
    ),
    CityLocation(
      name: '제주',
      latitude: 33.4996,
      longitude: 126.5312,
      regionLabel: '제주특별자치도 · 대한민국',
    ),
  ];

  bool samePlaceAs(CityLocation other) {
    return name == other.name &&
        (latitude - other.latitude).abs() < 0.01 &&
        (longitude - other.longitude).abs() < 0.01;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityLocation &&
        other.name == name &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.regionLabel == regionLabel;
  }

  @override
  int get hashCode => Object.hash(name, latitude, longitude, regionLabel);
}

/// Weather snapshot used to display conditions and compute recommendations.
class WeatherInfo {
  const WeatherInfo({
    required this.cityName,
    required this.temperatureCelsius,
    required this.condition,
    required this.updatedAt,
    this.regionLabel,
    this.apparentTemperatureCelsius,
    this.humidityPercent,
    this.windSpeedKmh,
    this.isFallback = false,
  });

  /// Provides safe default weather values when live data cannot be loaded.
  factory WeatherInfo.fallback({
    required String cityName,
    String? regionLabel,
    DateTime? updatedAt,
  }) {
    return WeatherInfo(
      cityName: cityName,
      regionLabel: regionLabel,
      temperatureCelsius: 18.0,
      apparentTemperatureCelsius: 18.0,
      humidityPercent: 50,
      windSpeedKmh: 8.0,
      condition: WeatherCondition.partlyCloudy,
      updatedAt: updatedAt ?? DateTime.now(),
      isFallback: true,
    );
  }

  final String cityName;
  final String? regionLabel;
  final double temperatureCelsius;
  final double? apparentTemperatureCelsius;
  final int? humidityPercent;
  final double? windSpeedKmh;
  final WeatherCondition condition;
  final DateTime updatedAt;
  final bool isFallback;

  /// Formats a Celsius value consistently to one decimal place.
  static String formatCelsius(double celsius) =>
      '${celsius.toStringAsFixed(1)}°C';

  String get formattedTemperature => formatCelsius(temperatureCelsius);

  String? get formattedApparentTemperature =>
      apparentTemperatureCelsius == null
          ? null
          : formatCelsius(apparentTemperatureCelsius!);
}
