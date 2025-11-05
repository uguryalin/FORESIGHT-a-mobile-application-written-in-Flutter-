import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';
import 'unit_service.dart';

class WeatherService {
  static const String _apiKey = 'd6f456606a4e4875a5f113036253110';
  static const String _baseUrl = 'http://api.weatherapi.com/v1';
  static const String _cityKey = 'last_selected_city';

  String _currentCity = 'London';

  // UnitService instance'ı
  final UnitService unitService = UnitService();

  // loadLastCity (NON-STATIC -is calling from Home Screen)
  Future<void> loadLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString(_cityKey);
    if (lastCity != null && lastCity.isNotEmpty) {
      _currentCity = lastCity;
    }
  }

  // saved the city to SharedPreferences  (private)
  Future<void> _saveCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, city);
  }

  // setCurrentCity (NON-STATIC - is calling from HomeScreen/SearchScreen)
  void setCurrentCity(String city) {
    _currentCity = city;
    _saveCity(city); // Save the city permanently
  }

  // static method to map weather condition codes to Material Icons
  static IconData _mapWeatherCodeToIcon(int conditionCode, bool isDay) {
    switch (conditionCode) {
      case 1000:
        return isDay ? Icons.wb_sunny : Icons.nights_stay;
      case 1003:
      case 1006:
      case 1009:
        return Icons.cloud;
      case 1030:
      case 1135:
        return Icons.foggy;
      case 1063:
      case 1150:
      case 1153:
      case 1180:
      case 1183:
      case 1186:
      case 1189:
      case 1192:
      case 1195:
      case 1243:
      case 1246:
        return Icons.grain;
      case 1069:
      case 1204:
      case 1207:
      case 1249:
      case 1252:
      case 1210:
      case 1213:
      case 1216:
      case 1219:
      case 1255:
        return Icons.ac_unit;
      case 1087:
      case 1273:
      case 1276:
        return Icons.flash_on;
      default:
        return Icons.cloudy_snowing;
    }
  }

  // public method to get Material Icon from condition code
  static IconData getMaterialIcon(String conditionCode, bool isDay) {
    try {
      return _mapWeatherCodeToIcon(int.parse(conditionCode), isDay);
    } catch (e) {
      return Icons.help_outline;
    }
  }

  Future<WeatherData> fetchWeather() async {
    // download and load unit preferences
    await unitService.loadUnits();

    final uri = Uri.parse(
        '$_baseUrl/forecast.json?key=$_apiKey&q=$_currentCity&days=7&aqi=no&alerts=no');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final current = json['current'];
      final location = json['location'];
      final forecast = json['forecast']['forecastday'] as List;

      final double currentTempC = (current['temp_c'] as num).toDouble();
      final double feelsLikeC = (current['feelslike_c'] as num).toDouble();
      final double windSpeedMph = (current['wind_mph'] as num).toDouble();
      final double pressureHpa = (current['pressure_mb'] as num).toDouble();

      // list of HourlyWeather (make conversions here)
      final List<HourlyWeather> hourlyForecast =
          (forecast.first['hour'] as List).take(6).map((item) {
        final double tempC = (item['temp_c'] as num).toDouble();
        final convertedTemp =
            unitService.convertTemperature(tempC, unitService.currentTempUnit);

        return HourlyWeather(
          time: '${DateTime.parse(item['time'] as String).hour}:00',
          temp: convertedTemp,
          iconCode: item['condition']['code'].toString(),
        );
      }).toList();

      // 2. list of DailyWeather (make conversions here)
      final List<DailyWeather> dailyForecast = forecast.map((item) {
        final date = DateTime.parse(item['date'] as String);
        final double maxTempC = (item['day']['maxtemp_c'] as num).toDouble();
        final double minTempC = (item['day']['mintemp_c'] as num).toDouble();

        final convertedMax = unitService.convertTemperature(
            maxTempC, unitService.currentTempUnit);
        final convertedMin = unitService.convertTemperature(
            minTempC, unitService.currentTempUnit);

        return DailyWeather(
          day: [
            'Mon',
            'Tue',
            'Wed',
            'Thu',
            'Fri',
            'Sat',
            'Sun'
          ][date.weekday - 1],
          maxTemp: convertedMax,
          minTemp: convertedMin,
          description: item['day']['condition']['text'] as String,
          iconCode: item['day']['condition']['code'].toString(),
        );
      }).toList();

      // Create and return the result object (Conversions are also made here)
      return WeatherData(
        city: location['name'] as String,
        currentTemp: unitService.convertTemperature(
            currentTempC, unitService.currentTempUnit),
        description: current['condition']['text'] as String,
        feelsLike: unitService.convertTemperature(
            feelsLikeC, unitService.currentTempUnit),
        windSpeed:
            unitService.convertWind(windSpeedMph, unitService.currentWindUnit),
        humidity: current['humidity'] as int,
        pressure: unitService.convertPressure(
            pressureHpa, unitService.currentPressureUnit), // BASINÇ DÖNÜŞÜMÜ
        currentIcon: current['condition']['code'].toString(),
        hourlyForecast: hourlyForecast,
        dailyForecast: dailyForecast,
      );
    } else {
      throw Exception(
          'Failed to load weather data: Status Code ${response.statusCode}');
    }
  }
}
