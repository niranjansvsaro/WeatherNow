import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../services/city_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_code_helper.dart';
import '../widgets/glass/glass_button.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/glass/glass_widgets.dart';
import '../widgets/weather_header.dart';

/// Screen 5 – My Cities (Multi-City Weather Tracking) matching Stitch L3
/// (`c5aafba0041744deb80bdd7b742da820`).
///
/// Features:
/// - Inline Open-Meteo city search with Add to Favorites / Select
/// - "Use My Current Location" quick button
/// - Horizontal "COMPARE CONDITIONS" Liquid Glass cards using live fetched data
/// - Vertical "SAVED CITIES" list with current weather, Current/Default badge,
///   Default Star toggle, Remove action, and No Saved Cities empty state
class CitiesScreen extends StatefulWidget {
  final CityService cityService;
  final CityModel? activeCity;
  final CityModel? defaultCity;
  final List<CityModel> favoriteCities;
  final Map<String, WeatherModel> cityWeatherCache;
  final bool useFahrenheit;
  final ValueChanged<CityModel> onSelectCity;
  final ValueChanged<CityModel> onAddFavorite;
  final ValueChanged<CityModel> onRemoveFavorite;
  final ValueChanged<CityModel> onSetDefaultCity;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onRefreshAll;

  const CitiesScreen({
    super.key,
    required this.cityService,
    required this.activeCity,
    required this.defaultCity,
    required this.favoriteCities,
    required this.cityWeatherCache,
    required this.useFahrenheit,
    required this.onSelectCity,
    required this.onAddFavorite,
    required this.onRemoveFavorite,
    required this.onSetDefaultCity,
    required this.onUseCurrentLocation,
    required this.onRefreshAll,
  });

  static String cacheKeyFor(CityModel city) =>
      '${city.latitude.toStringAsFixed(3)}_${city.longitude.toStringAsFixed(3)}';

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _hasSearched = false;
  String? _searchError;
  List<CityModel> _searchResults = const [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String raw) async {
    final query = raw.trim();
    if (query.isEmpty) {
      _clearSearch();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _searchError = null;
    });

    try {
      final results = await widget.cityService.searchCities(query);
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = results;
      });
    } on CityServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchError = 'Unable to search cities right now.';
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _hasSearched = false;
      _searchError = null;
      _searchResults = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final mutedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    final compareList = <CityModel>[
      if (widget.activeCity != null &&
          !widget.favoriteCities.contains(widget.activeCity))
        widget.activeCity!,
      ...widget.favoriteCities,
    ];

    return RefreshIndicator(
      onRefresh: () async => widget.onRefreshAll(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassSearchBar(
              controller: _searchController,
              onSubmitted: _performSearch,
              onClear: _clearSearch,
              hintText: 'Search cities to add...',
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: GlassButton(
                label: 'Use My Current Location',
                icon: Icons.my_location_rounded,
                isPrimary: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                onPressed: widget.onUseCurrentLocation,
              ),
            ),
            const SizedBox(height: 16),

            // Search Results Section
            if (_isSearching)
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: accent),
                    const SizedBox(height: 12),
                    Text(
                      'Searching cities...',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              )
            else if (_searchError != null)
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.cloud_off_rounded, size: 32, color: accent),
                    const SizedBox(height: 8),
                    Text(
                      _searchError!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: mutedText),
                    ),
                    const SizedBox(height: 12),
                    GlassButton(
                      label: 'Retry',
                      onPressed: () => _performSearch(_searchController.text),
                    ),
                  ],
                ),
              )
            else if (_hasSearched && _searchResults.isEmpty)
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 36, color: accent),
                    const SizedBox(height: 10),
                    Text(
                      'No cities found',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: primaryText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try another city name or clear your search.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              )
            else if (_hasSearched && _searchResults.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SEARCH RESULTS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: mutedText,
                          letterSpacing: 0.7,
                        ),
                  ),
                  GestureDetector(
                    onTap: _clearSearch,
                    child: Text(
                      'Clear',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final city in _searchResults) ...[
                _SearchResultCityTile(
                  city: city,
                  isFavorite: widget.favoriteCities.contains(city),
                  onSelect: () {
                    _clearSearch();
                    widget.onSelectCity(city);
                  },
                  onToggleFavorite: () {
                    if (widget.favoriteCities.contains(city)) {
                      widget.onRemoveFavorite(city);
                    } else {
                      widget.onAddFavorite(city);
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
            ],

            // Compare Conditions Horizontal Strip
            if (compareList.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'COMPARE CONDITIONS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: mutedText,
                          letterSpacing: 0.7,
                        ),
                  ),
                  Text(
                    '${compareList.length} ${compareList.length == 1 ? 'City' : 'Cities'}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 148,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: compareList.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final city = compareList[index];
                    final weather =
                        widget.cityWeatherCache[CitiesScreen.cacheKeyFor(city)];
                    return SizedBox(
                      width: 176,
                      child: _CompareCityCard(
                        city: city,
                        weather: weather,
                        useFahrenheit: widget.useFahrenheit,
                        onTap: () => widget.onSelectCity(city),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
            ],

            // Saved Cities Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SAVED CITIES',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: mutedText,
                        letterSpacing: 0.7,
                      ),
                ),
                Text(
                  '${widget.favoriteCities.length} Locations',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (widget.favoriteCities.isEmpty)
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.location_city_rounded, size: 40, color: accent),
                    const SizedBox(height: 12),
                    Text(
                      'No saved cities yet',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: primaryText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Search for cities above and tap the star or bookmark icon to compare weather side-by-side.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              )
            else
              for (final city in widget.favoriteCities) ...[
                _SavedCityRow(
                  city: city,
                  weather:
                      widget.cityWeatherCache[CitiesScreen.cacheKeyFor(city)],
                  isCurrentActive: widget.activeCity == city,
                  isDefault: widget.defaultCity == city,
                  useFahrenheit: widget.useFahrenheit,
                  onTap: () => widget.onSelectCity(city),
                  onSetDefault: () => widget.onSetDefaultCity(city),
                  onDelete: () => widget.onRemoveFavorite(city),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _SearchResultCityTile extends StatelessWidget {
  final CityModel city;
  final bool isFavorite;
  final VoidCallback onSelect;
  final VoidCallback onToggleFavorite;

  const _SearchResultCityTile({
    required this.city,
    required this.isFavorite,
    required this.onSelect,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final mutedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    return GlassCard(
      onTap: onSelect,
      enableBlur: false,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.16),
            ),
            child: Icon(Icons.location_on_rounded, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (city.subtitle.isNotEmpty)
                  Text(
                    city.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: mutedText),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onToggleFavorite,
            tooltip: isFavorite ? 'Saved' : 'Add to My Cities',
            icon: Icon(
              isFavorite
                  ? Icons.bookmark_added_rounded
                  : Icons.add_circle_outline_rounded,
              color: isFavorite ? AppColors.tertiaryAmber : accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareCityCard extends StatelessWidget {
  final CityModel city;
  final WeatherModel? weather;
  final bool useFahrenheit;
  final VoidCallback onTap;

  const _CompareCityCard({
    required this.city,
    required this.weather,
    required this.useFahrenheit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final mutedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    final icon = weather != null
        ? WeatherCodeHelper.iconFor(
            weather!.weatherCode,
            isDay: weather!.isDay,
          )
        : Icons.cloud_queue_rounded;
    final iconColor = weather != null && weather!.weatherCode <= 1 && weather!.isDay
        ? AppColors.tertiaryAmber
        : accent;

    return GlassCard(
      onTap: onTap,
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      weather?.condition.shortLabel ?? 'Loading...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: iconColor, size: 24),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    weather != null
                        ? AppConstants.formatTemperature(
                            weather!.temperatureCelsius,
                            useFahrenheit: useFahrenheit,
                          )
                        : '--°',
                    maxLines: 1,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: primaryText,
                          fontSize: 26,
                          fontWeight: FontWeight.w300,
                        ),
                  ),
                ),
              ),
              if (weather != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 11,
                        color: accent,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${weather!.relativeHumidity}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontSize: 10.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SavedCityRow extends StatelessWidget {
  final CityModel city;
  final WeatherModel? weather;
  final bool isCurrentActive;
  final bool isDefault;
  final bool useFahrenheit;
  final VoidCallback onTap;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _SavedCityRow({
    required this.city,
    required this.weather,
    required this.isCurrentActive,
    required this.isDefault,
    required this.useFahrenheit,
    required this.onTap,
    required this.onSetDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final mutedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    final icon = weather != null
        ? WeatherCodeHelper.iconFor(
            weather!.weatherCode,
            isDay: weather!.isDay,
          )
        : Icons.location_city_rounded;
    final minText = weather?.formattedMin(useFahrenheit: useFahrenheit);
    final maxText = weather?.formattedMax(useFahrenheit: useFahrenheit);

    return GlassCard(
      onTap: onTap,
      enableBlur: false,
      borderRadius: 18,
      borderColor: isCurrentActive ? accent.withValues(alpha: 0.55) : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: weather != null && weather!.weatherCode <= 1 && weather!.isDay
                  ? AppColors.tertiaryAmber
                  : accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    if (isCurrentActive) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Active',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: accent, fontSize: 10),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  weather != null
                      ? '${city.country.isNotEmpty ? '${city.country} • ' : ''}${WeatherHeader.formatTimeLabel(weather!.locationNow)}'
                      : (city.subtitle.isNotEmpty
                          ? city.subtitle
                          : 'Tap to load weather'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                weather != null
                    ? AppConstants.formatTemperature(
                        weather!.temperatureCelsius,
                        useFahrenheit: useFahrenheit,
                        includeUnit: false,
                      )
                    : '--°',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              if (maxText != null && minText != null)
                Text(
                  'H:$maxText L:$minText',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: mutedText, fontSize: 10),
                ),
            ],
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: onSetDefault,
            tooltip: isDefault ? 'Default city' : 'Set as default city',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              isDefault ? Icons.star_rounded : Icons.star_border_rounded,
              color: isDefault ? AppColors.tertiaryAmber : mutedText,
              size: 22,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Remove city',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: mutedText,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
