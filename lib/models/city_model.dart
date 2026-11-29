/// Represents a city or GPS location used to fetch weather forecasts.
class CityModel {
  final String name;
  final String? admin1;
  final String country;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  const CityModel({
    required this.name,
    this.admin1,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.isCurrentLocation = false,
  });

  /// Parses an entry from the Open-Meteo Geocoding API `results` array.
  factory CityModel.fromGeocodingJson(Map<String, dynamic> json) {
    final name = json['name'];
    final lat = json['latitude'];
    final lon = json['longitude'];
    if (name is! String || name.trim().isEmpty || lat is! num || lon is! num) {
      throw const FormatException('Invalid city result in geocoding response.');
    }

    final admin1Raw = json['admin1'];
    final countryRaw = json['country'];

    return CityModel(
      name: name.trim(),
      admin1: admin1Raw is String && admin1Raw.trim().isNotEmpty
          ? admin1Raw.trim()
          : null,
      country: countryRaw is String && countryRaw.trim().isNotEmpty
          ? countryRaw.trim()
          : '',
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
    );
  }

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      name: json['name'] as String,
      admin1: json['admin1'] as String?,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isCurrentLocation: (json['isCurrentLocation'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'admin1': admin1,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'isCurrentLocation': isCurrentLocation,
    };
  }

  /// Displays `"State, Country"` when region is available and distinct from name.
  String get subtitle {
    final parts = <String>[];
    if (admin1 != null &&
        admin1!.isNotEmpty &&
        admin1!.toLowerCase() != name.toLowerCase()) {
      parts.add(admin1!);
    }
    if (country.isNotEmpty) {
      parts.add(country);
    }
    return parts.join(', ');
  }

  /// Displays `"City, Country"` (or `"City"` if country is unavailable).
  String get displayName {
    if (country.isNotEmpty) {
      return '$name, $country';
    }
    return name;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityModel &&
        other.name == name &&
        other.country == country &&
        (other.latitude - latitude).abs() < 0.001 &&
        (other.longitude - longitude).abs() < 0.001;
  }

  @override
  int get hashCode => Object.hash(name, country, latitude.round(), longitude.round());
}
