class DailyWeather {
  final String day;
  final double maxTemp;
  final double minTemp;
  final String description;
  final String iconCode;

  DailyWeather({
    required this.day,
    required this.maxTemp,
    required this.minTemp,
    required this.description,
    required this.iconCode,
  });
}

class HourlyWeather {
  final String time;
  final double temp;
  final String iconCode;

  HourlyWeather({
    required this.time,
    required this.temp,
    required this.iconCode,
  });
}

class WeatherData {
  final String city;
  final double currentTemp;
  final String description;
  final double feelsLike;
  final double windSpeed;
  final int humidity;
  final double pressure;
  final String currentIcon;
  final List<HourlyWeather> hourlyForecast;
  final List<DailyWeather> dailyForecast;

  WeatherData({
    required this.city,
    required this.currentTemp,
    required this.description,
    required this.feelsLike,
    required this.windSpeed,
    required this.humidity,
    required this.pressure,
    required this.currentIcon,
    required this.hourlyForecast,
    required this.dailyForecast,
  });
}
