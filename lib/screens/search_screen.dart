import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../services/city_service.dart';
import '../utils/app_theme.dart';
import '../widgets/glass/glass_button.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/glass/glass_widgets.dart';

/// Quick City Search modal screen backed by the Open-Meteo Geocoding API.
class SearchScreen extends StatefulWidget {
  final CityService cityService;
  final List<CityModel> recentCities;
  final ValueChanged<CityModel> onCitySelected;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onClearRecent;

  const SearchScreen({
    super.key,
    required this.cityService,
    required this.recentCities,
    required this.onCitySelected,
    required this.onUseCurrentLocation,
    required this.onClearRecent,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  bool _isSearching = false;
  bool _hasSearched = false;
  String _lastQuery = '';
  String? _errorMessage;
  List<CityModel> _results = const [];
  late List<CityModel> _localRecentCities;

  @override
  void initState() {
    super.initState();
    _localRecentCities = List.of(widget.recentCities);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      _clearSearch();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _lastQuery = query;
      _errorMessage = null;
    });

    try {
      final cities = await widget.cityService.searchCities(query);
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _results = cities;
      });
    } on CityServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _results = const [];
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _results = const [];
        _errorMessage = 'Unable to search cities. Please try again.';
      });
    }
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _isSearching = false;
      _hasSearched = false;
      _lastQuery = '';
      _errorMessage = null;
      _results = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search Location',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: primaryText,
              ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Find the weather anywhere in the world instantly.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: secondaryText,
                    ),
              ),
              const SizedBox(height: 16),
              GlassSearchBar(
                controller: _controller,
                onSubmitted: _performSearch,
                onClear: _clearSearch,
                hintText: 'Search city name...',
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  label: 'Use My Current Location',
                  icon: Icons.my_location_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onUseCurrentLocation();
                  },
                ),
              ),
              const SizedBox(height: 22),
              _buildBody(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Searching cities...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return _SearchMessageCard(
        icon: Icons.cloud_off_rounded,
        title: 'Search unavailable',
        message: _errorMessage!,
        actionLabel: 'Try Again',
        onAction: () => _performSearch(_lastQuery),
      );
    }

    if (_hasSearched && _results.isEmpty) {
      return _SearchMessageCard(
        icon: Icons.search_off_rounded,
        title: 'No cities found',
        message:
            'We couldn\'t find "$_lastQuery". Check the spelling or try another city name.',
        actionLabel: 'Clear Search',
        onAction: _clearSearch,
      );
    }

    if (_hasSearched && _results.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            title: 'SEARCH RESULTS',
            trailingText: '${_results.length} found',
          ),
          const SizedBox(height: 10),
          for (final city in _results) ...[
            _CityResultTile(
              city: city,
              isRecent: false,
              onTap: () {
                Navigator.of(context).pop();
                widget.onCitySelected(city);
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
      );
    }

    if (_localRecentCities.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            title: 'RECENT SEARCHES',
            trailingText: 'Clear',
            onTrailingTap: () {
              setState(() {
                _localRecentCities = const [];
              });
              widget.onClearRecent();
            },
          ),
          const SizedBox(height: 10),
          for (final city in _localRecentCities) ...[
            _CityResultTile(
              city: city,
              isRecent: true,
              onTap: () {
                Navigator.of(context).pop();
                widget.onCitySelected(city);
              },
            ),
            const SizedBox(height: 10),
          ],
        ],
      );
    }

    return const _SearchMessageCard(
      icon: Icons.travel_explore_rounded,
      title: 'Search for a city',
      message:
          'Enter a city name such as Puducherry, Chennai, Bengaluru, or Mumbai and press search.',
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? trailingText;
  final VoidCallback? onTrailingTap;

  const _SectionTitle({
    required this.title,
    this.trailingText,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: secondaryText,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
              ),
        ),
        if (trailingText != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailingText!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: onTrailingTap != null ? primary : secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
      ],
    );
  }
}

class _CityResultTile extends StatelessWidget {
  final CityModel city;
  final bool isRecent;
  final VoidCallback onTap;

  const _CityResultTile({
    required this.city,
    required this.isRecent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return GlassCard(
      onTap: onTap,
      enableBlur: false,
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary.withValues(alpha: 0.16),
            ),
            child: Icon(
              isRecent ? Icons.history_rounded : Icons.location_on_rounded,
              color: primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: primaryText,
                        fontSize: 16,
                      ),
                ),
                if (city.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    city.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: secondaryText,
                        ),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            isRecent
                ? Icons.north_east_rounded
                : Icons.chevron_right_rounded,
            color: secondaryText,
          ),
        ],
      ),
    );
  }
}

class _SearchMessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SearchMessageCard({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary.withValues(alpha: 0.16),
            ),
            child: Icon(icon, size: 38, color: primary),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: primaryText,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: secondaryText,
                ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            GlassButton(
              label: actionLabel!,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
