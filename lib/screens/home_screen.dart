import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../services/weather_service.dart';
import '../models/weather_data.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  late Future<WeatherData> _weatherData;

  String get _tempSymbol => _weatherService.unitService
      .getUnitSymbol(_weatherService.unitService.currentTempUnit);
  String get _windSymbol => _weatherService.unitService
      .getUnitSymbol(_weatherService.unitService.currentWindUnit);
  String get _pressureSymbol => _weatherService.unitService
      .getUnitSymbol(_weatherService.unitService.currentPressureUnit);

  @override
  void initState() {
    super.initState();
    _loadAndFetchWeather();
  }

  Future<void> _loadAndFetchWeather() async {
    await Future.wait([
      _weatherService.loadLastCity(),
      _weatherService.unitService.loadUnits(),
    ]);

    setState(() {
      _weatherData = _weatherService.fetchWeather();
    });
  }

  void _refetchWeather() {
    setState(() {
      _weatherData = _weatherService.fetchWeather();
    });
  }

  void _navigateToSearchScreen(BuildContext context) async {
    final selectedCity = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SearchScreen(),
      ),
    );

    if (selectedCity != null && selectedCity is String) {
      _weatherService.setCurrentCity(selectedCity);
      _refetchWeather();
    }
  }

  void _navigateToSettingsScreen(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
    _loadAndFetchWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<WeatherData>(
              future: _weatherData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary));
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 40),
                          const SizedBox(height: 16),
                          Text(
                            'Data error: ${snapshot.error.toString()}',
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _refetchWeather,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                } else if (snapshot.hasData) {
                  final data = snapshot.data!;
                  return _buildWeatherContent(context, data);
                }

                return const Center(child: Text('No data available.'));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(BuildContext context, WeatherData data) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final String currentTemp = '${data.currentTemp.round()}°';
    final String description = data.description;
    final String city = data.city;

    final primaryColor =
        isDarkMode ? AppColors.primary : AppColors.primaryLight;
    final lightBgTextColor =
        isDarkMode ? AppColors.textDark : AppColors.lightBgText;

    final Color cardBgColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.highlightBlue;
    final Color cardTextColor =
        isDarkMode ? AppColors.textDark : AppColors.cardTextLight;
    final Color cardIconColor =
        isDarkMode ? AppColors.primaryLight : AppColors.cardTextLight;

    final String windSpeed = '${data.windSpeed.round()}${_windSymbol}';
    final int humidity = data.humidity;
    final String pressure = '${data.pressure.round()}${_pressureSymbol}';
    final String rainChance = '74%';

    final now = DateTime.now();
    final String dateString =
        '${_getDayAbbreviation(now.weekday)} | ${_getMonthAbbreviation(now.month)} ${now.day}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          _buildTopBar(context, city, primaryColor),
          const SizedBox(height: 32),
          Icon(
            WeatherService.getMaterialIcon(data.currentIcon, true),
            color: AppColors.accent,
            size: 100,
          ),
          const SizedBox(height: 24),
          Text(
            dateString,
            style: TextStyle(
              fontSize: 16,
              color: lightBgTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${currentTemp}${_tempSymbol.substring(1)}',
            style: TextStyle(
              fontSize: 80,
              fontWeight: FontWeight.w300,
              color: lightBgTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: lightBgTextColor,
            ),
          ),
          const SizedBox(height: 40),
          _buildWeatherDetailsCard(
              windSpeed,
              data.humidity,
              pressure,
              rainChance,
              '${data.feelsLike.round()}${_tempSymbol.substring(1)}',
              cardBgColor,
              cardTextColor,
              cardIconColor),
          const SizedBox(height: 40),
          _buildHourlyForecastTitle(dateString, lightBgTextColor, primaryColor),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: data.hourlyForecast.length,
              itemBuilder: (context, index) {
                final hourlyItem = data.hourlyForecast[index];

                String time = index == 0
                    ? 'Now'
                    : '${hourlyItem.time.split(':').first}:00';

                return _buildHourlyItem(
                    time,
                    WeatherService.getMaterialIcon(hourlyItem.iconCode, true),
                    '${hourlyItem.temp.round()}${_tempSymbol}',
                    '${(hourlyItem.temp * 0.15).round()}%',
                    cardBgColor,
                    cardTextColor,
                    cardIconColor);
              },
            ),
          ),
          const SizedBox(height: 32),
          _buildDailyForecastTitle(lightBgTextColor, primaryColor),
          const SizedBox(height: 16),
          Container(
            color: isDarkMode
                ? AppColors.backgroundDark
                : AppColors.backgroundLight,
            child: Column(
              children: data.dailyForecast.map((dayData) {
                final isFirst = data.dailyForecast.indexOf(dayData) == 0;

                return Column(
                  children: [
                    if (!isFirst)
                      Divider(
                        color: isDarkMode
                            ? AppColors.gray700.withOpacity(0.5)
                            : AppColors.lightBlueGray,
                        height: 2,
                        indent: 0,
                        endIndent: 0,
                      ),
                    _buildDailyForecastListItem(
                      dayData.day,
                      WeatherService.getMaterialIcon(dayData.iconCode, true),
                      '${(dayData.maxTemp * 0.1).round()}% rain',
                      '${dayData.maxTemp.round()}${_tempSymbol}',
                      '${dayData.minTemp.round()}${_tempSymbol}',
                      isDarkMode,
                      cardBgColor,
                      cardTextColor,
                      cardIconColor,
                      primaryColor,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, String city, Color primaryColor) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.add, size: 30, color: primaryColor),
              onPressed: () => _navigateToSearchScreen(context),
            ),
            Row(
              children: [
                Text(
                  city,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: primaryColor),
              ],
            ),
            PopupMenuButton<String>(
              onSelected: (String result) {
                if (result == 'profile') {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ProfileScreen()));
                } else if (result == 'settings') {
                  _navigateToSettingsScreen(context);
                }
              },
              color: Theme.of(context).cardTheme.color,
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings),
                      SizedBox(width: 8),
                      Text('Settings'),
                    ],
                  ),
                ),
              ],
              icon: Icon(Icons.more_vert, color: primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetailsCard(
      String windSpeed,
      int humidity,
      String pressure,
      String rainChance,
      String feelsLike,
      Color cardBgColor,
      Color cardTextColor,
      Color cardIconColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _buildDetailItem(context, Icons.thermostat, 'Feels Like', feelsLike,
                cardBgColor, cardTextColor, cardIconColor),
            const SizedBox(height: 16),
            _buildDetailItem(context, Icons.compress, 'Pressure', pressure,
                cardBgColor, cardTextColor, cardIconColor),
          ],
        ),
        const SizedBox(width: 16),
        Column(
          children: [
            _buildDetailItem(context, Icons.waves, 'Wind', windSpeed,
                cardBgColor, cardTextColor, cardIconColor),
            const SizedBox(height: 16),
            _buildDetailItem(context, Icons.water_damage, 'Humidity',
                '$humidity%', cardBgColor, cardTextColor, cardIconColor),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailItem(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      Color cardBgColor,
      Color cardTextColor,
      Color cardIconColor) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDarkMode ? AppColors.shadowDark : AppColors.shadowLight,
              blurRadius: 10,
            )
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: cardIconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isDarkMode
                      ? AppColors.gray400
                      : cardTextColor.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: cardTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyForecastTitle(
      String dateString, Color textColor, Color primaryColor) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            dateString,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Row(
            children: [
              Text(
                'Show full',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(Icons.keyboard_arrow_right, color: primaryColor, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyItem(
      String time,
      IconData icon,
      String temp,
      String rainChance,
      Color cardBgColor,
      Color cardTextColor,
      Color cardIconColor) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 60,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDarkMode
                  ? AppColors.gray700.withOpacity(0.3)
                  : AppColors.lightBlueGray)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            time,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: cardTextColor.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Icon(
            icon,
            color: AppColors.accent,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            temp,
            style: TextStyle(
              color: cardTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            rainChance,
            style: TextStyle(
              color: AppColors.primaryLight,
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyForecastTitle(Color textColor, Color primaryColor) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Forecast for 7 Days',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: primaryColor, size: 20),
        ],
      ),
    );
  }

  Widget _buildDailyForecastListItem(
    String day,
    IconData icon,
    String middleText,
    String high,
    String low,
    bool isDarkMode,
    Color cardBgColor,
    Color cardTextColor,
    Color cardIconColor,
    Color primaryColor,
  ) {
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightBgText;

    return Container(
      color: isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight,
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              day,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: isDarkMode
                    ? AppColors.gray400
                    : AppColors.lightBgText.withOpacity(0.8),
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  middleText,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  icon,
                  color: AppColors.accent,
                  size: 24,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              '$high/$low',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDayAbbreviation(int weekday) {
    return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][weekday - 1];
  }

  String _getMonthAbbreviation(int month) {
    return [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][month - 1];
  }
}
