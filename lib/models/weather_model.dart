import '../utils/constants.dart';
import '../utils/weather_code_helper.dart';

/// Represents a single hour entry from the Open-Meteo `hourly` array.
class HourlyForecastItem {
  final DateTime time;
  final double temperatureCelsius;
  final int? relativeHumidity;
  final double? dewPointCelsius;
  final int precipitationProbability;
  final double? precipitationMm;
  final int weatherCode;
  final double? uvIndex;
  final double? visibilityMeters;
  final double? windSpeedKmh;
  final double? windDirectionDegrees;
  final bool isDay;

  const HourlyForecastItem({
    required this.time,
    required this.temperatureCelsius,
    this.relativeHumidity,
    this.dewPointCelsius,
    required this.precipitationProbability,
    this.precipitationMm,
    required this.weatherCode,
    this.uvIndex,
    this.visibilityMeters,
    this.windSpeedKmh,
    this.windDirectionDegrees,
    required this.isDay,
  });

  WeatherConditionInfo get condition => WeatherCodeHelper.fromCode(weatherCode);

  String formattedTemperature({
    required bool useFahrenheit,
    bool includeUnit = false,
  }) {
    return AppConstants.formatTemperature(
      temperatureCelsius,
      useFahrenheit: useFahrenheit,
      includeUnit: includeUnit,
    );
  }
}

/// Represents a single day entry from the Open-Meteo `daily` array.
class DailyForecastItem {
  final DateTime date;
  final int weatherCode;
  final double maxTemperatureCelsius;
  final double minTemperatureCelsius;
  final DateTime? sunrise;
  final DateTime? sunset;
  final double? uvIndexMax;
  final int? precipitationProbabilityMax;
  final double? windSpeedMaxKmh;

  const DailyForecastItem({
    required this.date,
    required this.weatherCode,
    required this.maxTemperatureCelsius,
    required this.minTemperatureCelsius,
    this.sunrise,
    this.sunset,
    this.uvIndexMax,
    this.precipitationProbabilityMax,
    this.windSpeedMaxKmh,
  });

  WeatherConditionInfo get condition => WeatherCodeHelper.fromCode(weatherCode);

  String formattedMax({
    required bool useFahrenheit,
    bool includeUnit = false,
  }) {
    return AppConstants.formatTemperature(
      maxTemperatureCelsius,
      useFahrenheit: useFahrenheit,
      includeUnit: includeUnit,
    );
  }

  String formattedMin({
    required bool useFahrenheit,
    bool includeUnit = false,
  }) {
    return AppConstants.formatTemperature(
      minTemperatureCelsius,
      useFahrenheit: useFahrenheit,
      includeUnit: includeUnit,
    );
  }
}

/// Represents live current weather plus hourly and 7-day forecast data
/// parsed from the Open-Meteo Forecast API.
class WeatherModel {
  final double temperatureCelsius;
  final double apparentTemperatureCelsius;
  final int relativeHumidity;
  final double windSpeedKmh;
  final double? windDirectionDegrees;
  final double? surfacePressureHpa;
  final int weatherCode;
  final bool isDay;
  final DateTime? currentTime;
  final double? minTemperatureCelsius;
  final double? maxTemperatureCelsius;
  final List<HourlyForecastItem> hourlyForecast;
  final List<DailyForecastItem> dailyForecast;
  final DateTime fetchedAt;

  const WeatherModel({
    required this.temperatureCelsius,
    required this.apparentTemperatureCelsius,
    required this.relativeHumidity,
    required this.windSpeedKmh,
    this.windDirectionDegrees,
    this.surfacePressureHpa,
    required this.weatherCode,
    this.isDay = true,
    this.currentTime,
    this.minTemperatureCelsius,
    this.maxTemperatureCelsius,
    this.hourlyForecast = const [],
    this.dailyForecast = const [],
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
    final windDir = _readOptionalDouble(currentRaw, 'wind_direction_10m');
    final pressure = _readOptionalDouble(currentRaw, 'surface_pressure');
    final code = _readInt(currentRaw, 'weather_code');
    final isDay = _readIsDay(currentRaw['is_day']);
    final currentTime = AppConstants.tryParseApiDateTime(currentRaw['time']);

    final dailyList = _parseDaily(json['daily']);
    double? minTemp = dailyList.isNotEmpty
        ? dailyList.first.minTemperatureCelsius
        : null;
    double? maxTemp = dailyList.isNotEmpty
        ? dailyList.first.maxTemperatureCelsius
        : null;

    if (minTemp == null || maxTemp == null) {
      final dailyRaw = json['daily'];
      if (dailyRaw is Map<String, dynamic>) {
        minTemp ??= _readFirstDouble(dailyRaw['temperature_2m_min']);
        maxTemp ??= _readFirstDouble(dailyRaw['temperature_2m_max']);
      }
    }

    final hourlyList = _parseHourly(
      json['hourly'],
      dailyList: dailyList,
      fallbackCode: code,
    );

    return WeatherModel(
      temperatureCelsius: temp,
      apparentTemperatureCelsius: feelsLike,
      relativeHumidity: humidity,
      windSpeedKmh: windSpeed,
      windDirectionDegrees: windDir,
      surfacePressureHpa: pressure,
      weatherCode: code,
      isDay: isDay,
      currentTime: currentTime,
      minTemperatureCelsius: minTemp,
      maxTemperatureCelsius: maxTemp,
      hourlyForecast: hourlyList,
      dailyForecast: dailyList,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }

  WeatherConditionInfo get condition => WeatherCodeHelper.fromCode(weatherCode);

  WeatherVisualType get visualType =>
      WeatherCodeHelper.visualTypeFor(weatherCode, isDay: isDay);

  /// Reference local time of the forecast location.
  DateTime get locationNow => currentTime ?? fetchedAt;

  /// Returns up to 24 hourly forecast entries starting from the current local hour.
  List<HourlyForecastItem> get next24Hours {
    if (hourlyForecast.isEmpty) return const [];
    final ref = locationNow;
    final currentHourAnchor = DateTime(ref.year, ref.month, ref.day, ref.hour);

    var startIndex = hourlyForecast.indexWhere(
      (item) => !item.time.isBefore(currentHourAnchor),
    );
    if (startIndex < 0) {
      startIndex = 0;
    }
    return hourlyForecast.skip(startIndex).take(24).toList();
  }

  HourlyForecastItem? get currentHourItem {
    final slice = next24Hours;
    if (slice.isEmpty) return null;
    return slice.first;
  }

  DailyForecastItem? get todayDaily =>
      dailyForecast.isNotEmpty ? dailyForecast.first : null;

  double? get currentUvIndex =>
      currentHourItem?.uvIndex ?? todayDaily?.uvIndexMax;

  int? get currentPrecipitationProbability =>
      currentHourItem?.precipitationProbability ??
      todayDaily?.precipitationProbabilityMax;

  double? get currentPrecipitationMm => currentHourItem?.precipitationMm;

  double? get currentVisibilityMeters => currentHourItem?.visibilityMeters;

  double? get currentDewPointCelsius => currentHourItem?.dewPointCelsius;

  String? get windDirectionCompass => windDirectionDegrees != null
      ? AppConstants.windCompassDirection(windDirectionDegrees!)
      : null;

  DateTime? get todaySunrise => todayDaily?.sunrise;

  DateTime? get todaySunset => todayDaily?.sunset;

  /// Average humidity for a specific forecast [date] derived from hourly records.
  int? averageHumidityForDay(DateTime date) {
    final matches = hourlyForecast.where(
      (h) =>
          h.time.year == date.year &&
          h.time.month == date.month &&
          h.time.day == date.day &&
          h.relativeHumidity != null,
    );
    if (matches.isEmpty) return null;
    var sum = 0;
    var count = 0;
    for (final h in matches) {
      sum += h.relativeHumidity!;
      count++;
    }
    return count > 0 ? (sum / count).round() : null;
  }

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

  static List<HourlyForecastItem> _parseHourly(
    dynamic hourlyRaw, {
    required List<DailyForecastItem> dailyList,
    required int fallbackCode,
  }) {
    if (hourlyRaw is! Map<String, dynamic>) return const [];

    final times = hourlyRaw['time'];
    final temps = hourlyRaw['temperature_2m'];
    if (times is! List || temps is! List) return const [];

    final humidities = hourlyRaw['relative_humidity_2m'] as List?;
    final dewPoints = hourlyRaw['dew_point_2m'] as List?;
    final precips = hourlyRaw['precipitation_probability'] as List?;
    final precipMms = hourlyRaw['precipitation'] as List?;
    final codes = hourlyRaw['weather_code'] as List?;
    final uvs = hourlyRaw['uv_index'] as List?;
    final visibilities = hourlyRaw['visibility'] as List?;
    final windSpeeds = hourlyRaw['wind_speed_10m'] as List?;
    final windDirs = hourlyRaw['wind_direction_10m'] as List?;

    final items = <HourlyForecastItem>[];
    final count = times.length < temps.length ? times.length : temps.length;

    for (var i = 0; i < count; i++) {
      final dt = AppConstants.tryParseApiDateTime(times[i]);
      final tempVal = _numAt(temps, i);
      if (dt == null || tempVal == null) continue;

      final humidityVal = _intAt(humidities, i);
      final dewPointVal = _numAt(dewPoints, i);
      final precipVal = _intAt(precips, i) ?? 0;
      final precipMmVal = _numAt(precipMms, i);
      final codeVal = _intAt(codes, i) ?? fallbackCode;
      final uvVal = _numAt(uvs, i);
      final visVal = _numAt(visibilities, i);
      final windVal = _numAt(windSpeeds, i);
      final windDirVal = _numAt(windDirs, i);
      final isHourDay = _inferIsDayForHour(dt, dailyList);

      items.add(
        HourlyForecastItem(
          time: dt,
          temperatureCelsius: tempVal,
          relativeHumidity: humidityVal,
          dewPointCelsius: dewPointVal,
          precipitationProbability: precipVal.clamp(0, 100),
          precipitationMm: precipMmVal,
          weatherCode: codeVal,
          uvIndex: uvVal,
          visibilityMeters: visVal,
          windSpeedKmh: windVal,
          windDirectionDegrees: windDirVal,
          isDay: isHourDay,
        ),
      );
    }

    return items;
  }

  static bool _inferIsDayForHour(
    DateTime hourTime,
    List<DailyForecastItem> dailyList,
  ) {
    for (final day in dailyList) {
      if (day.date.year == hourTime.year &&
          day.date.month == hourTime.month &&
          day.date.day == hourTime.day &&
          day.sunrise != null &&
          day.sunset != null) {
        return !hourTime.isBefore(day.sunrise!) &&
            hourTime.isBefore(day.sunset!);
      }
    }
    return hourTime.hour >= 6 && hourTime.hour < 18;
  }

  static List<DailyForecastItem> _parseDaily(dynamic dailyRaw) {
    if (dailyRaw is! Map<String, dynamic>) return const [];

    final times = dailyRaw['time'];
    final maxTemps = dailyRaw['temperature_2m_max'];
    final minTemps = dailyRaw['temperature_2m_min'];
    if (times is! List || maxTemps is! List || minTemps is! List) {
      return const [];
    }

    final codes = dailyRaw['weather_code'] as List?;
    final sunrises = dailyRaw['sunrise'] as List?;
    final sunsets = dailyRaw['sunset'] as List?;
    final uvs = dailyRaw['uv_index_max'] as List?;
    final precips = dailyRaw['precipitation_probability_max'] as List?;
    final windSpeeds = dailyRaw['wind_speed_10m_max'] as List?;

    var count = times.length;
    if (maxTemps.length < count) count = maxTemps.length;
    if (minTemps.length < count) count = minTemps.length;

    final items = <DailyForecastItem>[];
    for (var i = 0; i < count; i++) {
      final date = AppConstants.tryParseApiDateTime(times[i]);
      final maxT = _numAt(maxTemps, i);
      final minT = _numAt(minTemps, i);
      if (date == null || maxT == null || minT == null) continue;

      items.add(
        DailyForecastItem(
          date: date,
          weatherCode: _intAt(codes, i) ?? 0,
          maxTemperatureCelsius: maxT,
          minTemperatureCelsius: minT,
          sunrise: _dateTimeAt(sunrises, i),
          sunset: _dateTimeAt(sunsets, i),
          uvIndexMax: _numAt(uvs, i),
          precipitationProbabilityMax: _intAt(precips, i),
          windSpeedMaxKmh: _numAt(windSpeeds, i),
        ),
      );
    }

    return items.take(7).toList();
  }

  static bool _readIsDay(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value.toInt() == 1;
    return true;
  }

  static double _readDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is num) return value.toDouble();
    throw FormatException('Missing or invalid numeric field: $key');
  }

  static double? _readOptionalDouble(Map<String, dynamic> map, String key) {
    final value = map[key];
    return value is num ? value.toDouble() : null;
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

  static double? _numAt(List? list, int index) {
    if (list == null || index >= list.length) return null;
    final val = list[index];
    return val is num ? val.toDouble() : null;
  }

  static int? _intAt(List? list, int index) {
    if (list == null || index >= list.length) return null;
    final val = list[index];
    if (val is int) return val;
    if (val is num) return val.round();
    return null;
  }

  static DateTime? _dateTimeAt(List? list, int index) {
    if (list == null || index >= list.length) return null;
    return AppConstants.tryParseApiDateTime(list[index]);
  }
}
