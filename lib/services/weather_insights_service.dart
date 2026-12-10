import '../models/air_quality_model.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import '../widgets/weather_header.dart';

/// Calculated outdoor window derived strictly from hourly forecast slots.
class OutdoorActivityWindow {
  final String title;
  final String subtitle;
  final String timeRangeLabel;
  final bool isFavorable;

  const OutdoorActivityWindow({
    required this.title,
    required this.subtitle,
    required this.timeRangeLabel,
    required this.isFavorable,
  });
}

/// Complete rule-based weather insights bundle computed from real Open-Meteo
/// Forecast & Air Quality API telemetry. Never uses fake values or medical
/// claims.
class WeatherInsightsBundle {
  final String todaySummary;
  final int? peakRainProbability;
  final String rainHeadline;
  final String rainDetail;
  final double temperatureSwingCelsius;
  final String tempSwingHeadline;
  final String tempSwingDetail;
  final double? peakUvIndex;
  final String uvHeadline;
  final String uvDetail;
  final List<OutdoorActivityWindow> activityWindows;
  final String airQualityTitle;
  final String airQualityDetail;
  final int? aqiValue;
  final String aqiCategory;

  const WeatherInsightsBundle({
    required this.todaySummary,
    required this.peakRainProbability,
    required this.rainHeadline,
    required this.rainDetail,
    required this.temperatureSwingCelsius,
    required this.tempSwingHeadline,
    required this.tempSwingDetail,
    required this.peakUvIndex,
    required this.uvHeadline,
    required this.uvDetail,
    required this.activityWindows,
    required this.airQualityTitle,
    required this.airQualityDetail,
    required this.aqiValue,
    required this.aqiCategory,
  });
}

/// Transparent threshold-based insights generator driven by Open-Meteo data.
class WeatherInsightsService {
  const WeatherInsightsService();

  WeatherInsightsBundle generate({
    required CityModel city,
    required WeatherModel weather,
    AirQualityModel? airQuality,
    AqiScale aqiScale = AqiScale.usAqi,
    required bool useFahrenheit,
  }) {
    final next24 = weather.next24Hours;
    final condition = weather.condition;
    final tempText = AppConstants.formatTemperature(
      weather.temperatureCelsius,
      useFahrenheit: useFahrenheit,
    );
    final windKmh = weather.windSpeedKmh.round();
    final windDir = weather.windDirectionCompass;
    final windPhrase =
        windDir != null ? '$windKmh km/h $windDir winds' : '$windKmh km/h winds';

    // 1. Rain probability analysis
    int? peakRain = weather.currentPrecipitationProbability;
    HourlyForecastItem? peakRainHour;
    for (final hour in next24) {
      if (peakRain == null || hour.precipitationProbability > peakRain) {
        peakRain = hour.precipitationProbability;
        peakRainHour = hour;
      }
    }
    final rainPct = peakRain;
    final String rainHeadline;
    final String rainDetail;
    if (rainPct == null) {
      rainHeadline = 'Data unavailable';
      rainDetail = 'Hourly precipitation probability was not returned.';
    } else if (rainPct >= 60) {
      final atTime = peakRainHour != null
          ? ' peaking around ${WeatherHeader.formatHourLabel(peakRainHour.time)}'
          : '';
      rainHeadline = 'High rain chance ($rainPct%)';
      rainDetail = 'Consider carrying an umbrella today$atTime.';
    } else if (rainPct >= 30) {
      final atTime = peakRainHour != null
          ? ' near ${WeatherHeader.formatHourLabel(peakRainHour.time)}'
          : '';
      rainHeadline = 'Possible showers ($rainPct%)';
      rainDetail = 'Light or passing rain possible$atTime.';
    } else {
      rainHeadline = 'Low chance ($rainPct%)';
      rainDetail = 'Mostly dry conditions expected over the next 24 hours.';
    }

    // 2. Temperature change / diurnal swing
    final todayMin = weather.minTemperatureCelsius ?? weather.temperatureCelsius;
    final todayMax = weather.maxTemperatureCelsius ?? weather.temperatureCelsius;
    final swingC = (todayMax - todayMin).abs();

    double? tomorrowDeltaC;
    if (weather.dailyForecast.length >= 2) {
      tomorrowDeltaC = weather.dailyForecast[1].maxTemperatureCelsius -
          weather.dailyForecast[0].maxTemperatureCelsius;
    }

    final String tempSwingHeadline;
    final String tempSwingDetail;
    if (tomorrowDeltaC != null && tomorrowDeltaC.abs() >= 2.0) {
      tempSwingHeadline = AppConstants.formatTemperatureDelta(
        tomorrowDeltaC,
        useFahrenheit: useFahrenheit,
      );
      tempSwingDetail = tomorrowDeltaC > 0
          ? 'Tomorrow trends warmer than today\'s high.'
          : 'Tomorrow trends cooler than today\'s high.';
    } else {
      tempSwingHeadline = AppConstants.formatTemperatureDelta(
        swingC,
        useFahrenheit: useFahrenheit,
      );
      tempSwingDetail = swingC >= 8
          ? 'Wide day-to-night spread; layer clothing for evening cooling.'
          : weather.temperatureCelsius < 16
              ? 'Cool temperatures ($tempText); warmer clothing advised.'
              : 'Steady temperature range expected across today.';
    }

    // 3. UV exposure guidance
    double? peakUv = weather.currentUvIndex;
    for (final hour in next24) {
      if (hour.uvIndex != null && (peakUv == null || hour.uvIndex! > peakUv)) {
        peakUv = hour.uvIndex;
      }
    }
    final String uvHeadline;
    final String uvDetail;
    if (peakUv == null) {
      uvHeadline = 'UV data unavailable';
      uvDetail = 'UV index telemetry was not included in the forecast.';
    } else if (peakUv >= 8) {
      uvHeadline = 'Very High UV (${peakUv.toStringAsFixed(1)})';
      uvDetail =
          'Strong solar radiation expected. Seek shade during midday hours and use sun protection.';
    } else if (peakUv >= 6) {
      uvHeadline = 'SPF 30+ recommended (${peakUv.toStringAsFixed(1)} High)';
      uvDetail =
          'UV index reaches High levels. Sunglasses and sun protection are advised outdoors.';
    } else if (peakUv >= 3) {
      uvHeadline = 'Moderate UV (${peakUv.toStringAsFixed(1)})';
      uvDetail =
          'Moderate daytime sun exposure; basic sun protection recommended at midday.';
    } else {
      uvHeadline = 'Low UV (${peakUv.toStringAsFixed(1)})';
      uvDetail = 'Minimal UV exposure expected for outdoor activities.';
    }

    // 4. Outdoor activity windows computed from hourly slots
    final windows = _computeActivityWindows(
      next24: next24,
      weather: weather,
      useFahrenheit: useFahrenheit,
    );

    // 5. Today's summary sentence from live API metrics
    final String windNote = weather.windSpeedKmh >= 35
        ? 'Use caution outdoors due to strong $windPhrase.'
        : 'Expect $windPhrase and ${weather.relativeHumidity}% humidity.';
    final String precipNote = (rainPct != null && rainPct >= 50)
        ? 'Carry an umbrella with up to $rainPct% rain chance ahead.'
        : (peakUv != null && peakUv >= 6)
            ? 'Peak UV reaches ${peakUv.toStringAsFixed(0)} (${AppConstants.uvCategoryLabel(peakUv)}), so plan shade breaks midday.'
            : 'Conditions look comfortable across ${city.name}.';
    final todaySummary =
        '${condition.label} at $tempText in ${city.name}. $windNote $precipNote';

    // 6. Air quality summary from live AirQualityModel
    final aqiVal = airQuality?.valueForScale(aqiScale);
    final aqiCat = airQuality?.categoryForScale(aqiScale);
    final String aqTitle;
    final String aqDetail;
    if (airQuality == null || aqiVal == null || aqiCat == null) {
      aqTitle = 'Air quality unavailable';
      aqDetail =
          'Live air quality telemetry could not be loaded for this location.';
    } else {
      final pm25Str = airQuality.pm25 != null
          ? 'PM2.5 ${airQuality.pm25!.toStringAsFixed(1)} ${airQuality.pm25Unit}'
          : aqiScale.displayLabel;
      aqTitle = '${aqiScale.displayLabel} $aqiVal • ${aqiCat.label}';
      aqDetail = '$pm25Str — ${aqiCat.guidance}';
    }

    return WeatherInsightsBundle(
      todaySummary: todaySummary,
      peakRainProbability: rainPct,
      rainHeadline: rainHeadline,
      rainDetail: rainDetail,
      temperatureSwingCelsius: swingC,
      tempSwingHeadline: tempSwingHeadline,
      tempSwingDetail: tempSwingDetail,
      peakUvIndex: peakUv,
      uvHeadline: uvHeadline,
      uvDetail: uvDetail,
      activityWindows: windows,
      airQualityTitle: aqTitle,
      airQualityDetail: aqDetail,
      aqiValue: aqiVal,
      aqiCategory: aqiCat?.label ?? 'Unavailable',
    );
  }

  List<OutdoorActivityWindow> _computeActivityWindows({
    required List<HourlyForecastItem> next24,
    required WeatherModel weather,
    required bool useFahrenheit,
  }) {
    if (next24.isEmpty) {
      return [
        OutdoorActivityWindow(
          title: 'Current Window',
          subtitle:
              '${weather.condition.label} at ${AppConstants.formatTemperature(weather.temperatureCelsius, useFahrenheit: useFahrenheit)} with ${weather.windSpeedKmh.round()} km/h wind.',
          timeRangeLabel: 'Now',
          isFavorable: weather.windSpeedKmh < 35 && weather.weatherCode < 51,
        ),
      ];
    }

    final scored = <(HourlyForecastItem, double)>[];
    for (final h in next24.take(18)) {
      var score = 100.0;
      score -= h.precipitationProbability * 1.1;
      final wind = h.windSpeedKmh ?? weather.windSpeedKmh;
      if (wind > 28) score -= (wind - 28) * 1.5;
      if (h.temperatureCelsius > 34) score -= (h.temperatureCelsius - 34) * 4;
      if (h.temperatureCelsius < 12) score -= (12 - h.temperatureCelsius) * 3;
      if (h.uvIndex != null && h.uvIndex! > 7) score -= (h.uvIndex! - 7) * 5;
      scored.add((h, score));
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final bestFirst = scored.first.$1;
    final bestTemp = AppConstants.formatTemperature(
      bestFirst.temperatureCelsius,
      useFahrenheit: useFahrenheit,
    );
    final firstWind =
        (bestFirst.windSpeedKmh ?? weather.windSpeedKmh).round();

    final results = <OutdoorActivityWindow>[
      OutdoorActivityWindow(
        title: bestFirst.isDay ? 'Best Daytime Window' : 'Calm Evening Window',
        subtitle:
            '${bestFirst.condition.label} • $bestTemp, ${bestFirst.precipitationProbability}% rain, $firstWind km/h wind.',
        timeRangeLabel: WeatherHeader.formatHourLabel(bestFirst.time),
        isFavorable: scored.first.$2 >= 55,
      ),
    ];

    HourlyForecastItem? secondPick;
    for (final entry in scored.skip(1)) {
      if ((entry.$1.time.difference(bestFirst.time).inHours).abs() >= 3) {
        secondPick = entry.$1;
        break;
      }
    }

    if (secondPick != null) {
      final secondTemp = AppConstants.formatTemperature(
        secondPick.temperatureCelsius,
        useFahrenheit: useFahrenheit,
      );
      final secondWind =
          (secondPick.windSpeedKmh ?? weather.windSpeedKmh).round();
      results.add(
        OutdoorActivityWindow(
          title: secondPick.isDay ? 'Outdoor Exercise Slot' : 'Evening Walk',
          subtitle:
              '${secondPick.condition.label} • $secondTemp, ${secondPick.precipitationProbability}% rain, $secondWind km/h wind.',
          timeRangeLabel: WeatherHeader.formatHourLabel(secondPick.time),
          isFavorable: secondPick.precipitationProbability < 45 && secondWind < 35,
        ),
      );
    }

    return results;
  }
}
