import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<String> _recentSearches = [];

  List<Map<String, dynamic>> _citySuggestions = [
    {'city': 'Paris', 'country': 'France', 'isFavorite': false},
    {'city': 'Sydney', 'country': 'Australia', 'isFavorite': false},
    {'city': 'Berlin', 'country': 'Germany', 'isFavorite': false},
    {'city': 'Toronto', 'country': 'Canada', 'isFavorite': false},
    {'city': 'London', 'country': 'United Kingdom', 'isFavorite': false},
    {'city': 'Istanbul', 'country': 'Turkey', 'isFavorite': true},
  ];

  List<Map<String, dynamic>> _filteredSuggestions = [];

  @override
  void initState() {
    super.initState();
    _filteredSuggestions = _citySuggestions;
    _searchController.addListener(_filterSuggestions);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterSuggestions);
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFavorite(int index) {
    setState(() {
      final city = _filteredSuggestions[index];

      final mainIndex =
          _citySuggestions.indexWhere((item) => item['city'] == city['city']);
      if (mainIndex != -1) {
        _citySuggestions[mainIndex]['isFavorite'] = !city['isFavorite'];

        if (_citySuggestions[mainIndex]['isFavorite']) {
          final itemToMove = _citySuggestions.removeAt(mainIndex);
          _citySuggestions.insert(0, itemToMove);
        }
      }

      _filterSuggestions();
    });
  }

  void _filterSuggestions() {
    final searchText = _searchController.text.toLowerCase();

    setState(() {
      _filteredSuggestions = _citySuggestions.where((item) {
        return item['city'].toLowerCase().contains(searchText) ||
            item['country'].toLowerCase().contains(searchText);
      }).toList();
    });
  }

  void _selectCity(String city) {
    setState(() {
      if (_recentSearches.contains(city)) {
        _recentSearches.remove(city);
      }
      _recentSearches.insert(0, city);

      if (_recentSearches.length > 3) {
        _recentSearches.removeLast();
      }
    });

    Navigator.pop(context, city);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightText;

    final searchText = _searchController.text;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAppBar(context, textColor),
          _buildSearchBar(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (searchText.isEmpty && _recentSearches.isNotEmpty) ...[
                    _buildSectionTitle('Recent Searches', textColor),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: _recentSearches
                          .map((city) =>
                              _buildTag(city, context, () => _selectCity(city)))
                          .toList(),
                    ),
                  ],
                  _buildSectionTitle('City Suggestions', textColor),
                  _buildCityList(context, _filteredSuggestions),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color textColor) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back,
                  color: Theme.of(context).appBarTheme.iconTheme?.color),
            ),
            const SizedBox(width: 24),
            Text(
              'Manage location',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final searchBg =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final hintColor = isDarkMode
        ? AppColors.gray700
        : AppColors.primaryLight.withOpacity(0.5);
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        height: 48,
        child: TextField(
          controller: _searchController,
          onChanged: (_) => _filterSuggestions(),
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: 'Search Your City',
            hintStyle: TextStyle(color: hintColor),
            prefixIcon: Icon(Icons.search, color: hintColor),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0, left: 0),
      child: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTag(String city, BuildContext context, VoidCallback onTap) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final tagBg = isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final tagText = isDarkMode ? AppColors.textDark : AppColors.lightText;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: tagBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray),
        ),
        child: Text(
          city,
          style: TextStyle(color: tagText, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildCityList(
      BuildContext context, List<Map<String, dynamic>> suggestions) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final item = suggestions[index];
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        final cardColor =
            isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
        final cityText = isDarkMode ? AppColors.textDark : AppColors.lightText;
        final starColor =
            item['isFavorite'] ? AppColors.accent : AppColors.gray400;

        const String tempRange = '20°/24°';
        const String condition = 'Heavy rain';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: InkWell(
            onTap: () => _selectCity(item['city']),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.lightBlueGray),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item['city'],
                            style: TextStyle(
                              color: cityText,
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                          ),
                          Icon(Icons.location_on,
                              color: AppColors.primaryLight.withOpacity(0.8),
                              size: 16),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tempRange,
                        style:
                            TextStyle(color: AppColors.gray400, fontSize: 14),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.cloudy_snowing,
                          color: AppColors.accent, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        condition,
                        style: TextStyle(
                            color: AppColors.primaryLight,
                            fontSize: 16,
                            fontWeight: FontWeight.w500),
                      ),
                      IconButton(
                        icon: Icon(
                          item['isFavorite'] ? Icons.star : Icons.star_border,
                          color: starColor,
                        ),
                        onPressed: () => _toggleFavorite(index),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
