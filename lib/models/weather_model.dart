import '../utils/constants.dart';
import '../utils/weather_code_helper.dart';

/// Represents live current weather data parsed from the Open-Meteo Forecast API.
class WeatherModel {
  final double temperatureCelsius;
  final double apparentTemperatureCelsius;
  final int relativeHumidity;
  final double windSpeedKmh;
  final int weatherCode;
  final double? minTemperatureCelsius;
  final double? maxTemperatureCelsius;
  final DateTime fetchedAt;

  const WeatherModel({
    required this.temperatureCelsius,
    required this.apparentTemperatureCelsius,
    required this.relativeHumidity,
    required this.windSpeedKmh,
    required this.weatherCode,
    this.minTemperatureCelsius,
    this.maxTemperatureCelsius,
    required this.fetchedAt,
  });

  /// Parses an Open-Meteo `/v1/forecast` JSON response into a [WeatherModel].
  factory WeatherModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final currentRaw = json['current'];
    if (currentRaw is! Map<String, dynamic>) {
      throw const FormatException('Missing current weather object in response.');
    }

    final temp = _readDouble(currentRaw, 'temperature_2m');
    final feelsLike = _readDouble(currentRaw, 'apparent_temperature');
    final humidity = _readInt(currentRaw, 'relative_humidity_2m');
    final windSpeed = _readDouble(currentRaw, 'wind_speed_10m');
    final code = _readInt(currentRaw, 'weather_code');

    double? minTemp;
    double? maxTemp;
    final dailyRaw = json['daily'];
    if (dailyRaw is Map<String, dynamic>) {
      minTemp = _readFirstDouble(dailyRaw['temperature_2m_min']);
      maxTemp = _readFirstDouble(dailyRaw['temperature_2m_max']);
    }

    return WeatherModel(
      temperatureCelsius: temp,
      apparentTemperatureCelsius: feelsLike,
      relativeHumidity: humidity,
      windSpeedKmh: windSpeed,
      weatherCode: code,
      minTemperatureCelsius: minTemp,
      maxTemperatureCelsius: maxTemp,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }

  WeatherConditionInfo get condition => WeatherCodeHelper.fromCode(weatherCode);

  String formattedTemperature({required bool useFahrenheit}) {
    return AppConstants.formatTemperature(
      temperatureCelsius,
      useFahrenheit: useFahrenheit,
      includeUnit: false,
    );
  }

  String formattedFeelsLike({required bool useFahrenheit}) {
    return AppConstants.formatTemperature(
      apparentTemperatureCelsius,
      useFahrenheit: useFahrenheit,
    );
  }

  String? formattedMin({required bool useFahrenheit}) {
    if (minTemperatureCelsius == null) return null;
    return AppConstants.formatTemperature(
      minTemperatureCelsius!,
      useFahrenheit: useFahrenheit,
      includeUnit: false,
    );
  }

  String? formattedMax({required bool useFahrenheit}) {
    if (maxTemperatureCelsius == null) return null;
    return AppConstants.formatTemperature(
      maxTemperatureCelsius!,
      useFahrenheit: useFahrenheit,
      includeUnit: false,
    );
  }

  static double _readDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw FormatException('Missing or invalid numeric field: $key');
  }

  static int _readInt(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num) return value.round();
    throw FormatException('Missing or invalid integer field: $key');
  }

  static double? _readFirstDouble(dynamic list) {
    if (list is List && list.isNotEmpty && list.first is num) {
      return (list.first as num).toDouble();
    }
    return null;
  }
}
