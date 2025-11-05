import 'package:shared_preferences/shared_preferences.dart';

const String defaultTempUnit = 'Celsius';
const String defaultWindUnit = 'km/h';
const String defaultPressureUnit = 'hPa';

class UnitService {
  static const String _tempKey = 'temp_unit';
  static const String _windKey = 'wind_unit';
  static const String _pressureKey = 'pressure_unit';

  String currentTempUnit = defaultTempUnit;
  String currentWindUnit = defaultWindUnit;
  String currentPressureUnit = defaultPressureUnit;

  Future<void> loadUnits() async {
    final prefs = await SharedPreferences.getInstance();
    currentTempUnit = prefs.getString(_tempKey) ?? defaultTempUnit;
    currentWindUnit = prefs.getString(_windKey) ?? defaultWindUnit;
    currentPressureUnit = prefs.getString(_pressureKey) ?? defaultPressureUnit;
  }

  Future<void> saveTempUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tempKey, unit);
    currentTempUnit = unit;
  }

  Future<void> saveWindUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_windKey, unit);
    currentWindUnit = unit;
  }

  Future<void> savePressureUnit(String unit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pressureKey, unit);
    currentPressureUnit = unit;
  }
  
  double convertTemperature(double celsius, String targetUnit) {
    switch (targetUnit) {
      case 'Fahrenheit':
        // C to F: (C * 9/5) + 32
        return (celsius * 9 / 5) + 32;
      case 'Kelvin':
        // C to K: C + 273.15
        return celsius + 273.15;
      case 'Celsius':
      default:
        return celsius;
    }
  }
  
  double convertWind(double mph, String targetUnit) {
    switch (targetUnit) {
      case 'km/h':
        return mph * 1.60934;
      case 'm/s':
        return mph * 0.44704;
      case 'mph':
      default:
        return mph;
    }
  }

  double convertPressure(double hPa, String targetUnit) {
    switch (targetUnit) {
      case 'inHg':
        return hPa / 33.8638;
      case 'mmHg':
        return hPa * 0.75006;
      case 'hPa':
      default:
        return hPa;
    }
  }

  String getUnitSymbol(String unit) {
    switch (unit) {
      case 'Celsius': return '°C';
      case 'Fahrenheit': return '°F';
      case 'Kelvin': return 'K';
      case 'km/h': return ' km/h';
      case 'mph': return ' mph';
      case 'm/s': return ' m/s';
      case 'hPa': return ' hPa';
      case 'inHg': return ' inHg';
      case 'mmHg': return ' mmHg';
      default: return '';
    }
  }
}