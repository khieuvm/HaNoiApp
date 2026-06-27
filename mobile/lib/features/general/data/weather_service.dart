import 'package:dio/dio.dart';

class WeatherData {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final int precipitationProbability;

  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    this.precipitationProbability = 0,
  });

  String get weatherDescription {
    // WMO Weather interpretation codes
    switch (weatherCode) {
      case 0:
        return 'Trời quang';
      case 1:
        return 'Gần như quang';
      case 2:
        return 'Có mây rải rác';
      case 3:
        return 'Nhiều mây';
      case 45:
      case 48:
        return 'Sương mù';
      case 51:
      case 53:
      case 55:
        return 'Mưa phùn';
      case 61:
      case 63:
        return 'Mưa nhỏ';
      case 65:
        return 'Mưa to';
      case 71:
      case 73:
      case 75:
        return 'Tuyết rơi';
      case 80:
      case 81:
      case 82:
        return 'Mưa rào';
      case 95:
        return 'Giông';
      case 96:
      case 99:
        return 'Giông kèm mưa đá';
      default:
        return 'Không rõ';
    }
  }

  IconType get weatherIcon {
    if (weatherCode == 0 || weatherCode == 1) return IconType.sunny;
    if (weatherCode == 2) return IconType.partlyCloudy;
    if (weatherCode == 3) return IconType.cloudy;
    if (weatherCode == 45 || weatherCode == 48) return IconType.foggy;
    if (weatherCode >= 51 && weatherCode <= 67) return IconType.rainy;
    if (weatherCode >= 71 && weatherCode <= 77) return IconType.snowy;
    if (weatherCode >= 80 && weatherCode <= 82) return IconType.rainy;
    if (weatherCode >= 95) return IconType.thunderstorm;
    return IconType.cloudy;
  }
}

enum IconType { sunny, partlyCloudy, cloudy, foggy, rainy, snowy, thunderstorm }

class WeatherService {
  static final _dio = Dio();

  /// Fetch current weather for Hanoi using Open-Meteo (free, no API key)
  static Future<WeatherData?> fetchHanoiWeather() async {
    try {
      final res = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': '21.0285',
          'longitude': '105.8542',
          'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
          'daily': 'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
          'timezone': 'Asia/Ho_Chi_Minh',
          'forecast_days': '1',
        },
      );
      final current = res.data['current'];
      final daily = res.data['daily'];
      return WeatherData(
        temperature: (current['temperature_2m'] as num).toDouble(),
        feelsLike: (current['apparent_temperature'] as num).toDouble(),
        humidity: (current['relative_humidity_2m'] as num).toInt(),
        windSpeed: (current['wind_speed_10m'] as num).toDouble(),
        weatherCode: (current['weather_code'] as num).toInt(),
        tempMax: (daily['temperature_2m_max'][0] as num).toDouble(),
        tempMin: (daily['temperature_2m_min'][0] as num).toDouble(),
        precipitationProbability: (daily['precipitation_probability_max']?[0] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}
