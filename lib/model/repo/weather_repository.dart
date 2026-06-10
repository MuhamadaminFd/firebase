import 'package:http/http.dart' as http;
import 'dart:convert';
import '../data/weather_model.dart';

class WeatherRepository {
  static const String apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getWeatherByCity(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/weather?q=$cityName&units=metric&appid=$apiKey',
        ),
      );

      if (response.statusCode == 200) {
        return Weather.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else {
        throw Exception('Error loading weather');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Weather> getWeatherByCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/weather?lat=$latitude&lon=$longitude&units=metric&appid=$apiKey',
        ),
      );

      if (response.statusCode == 200) {
        return Weather.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error loading weather');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<ForecastDay>> getForecast(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/forecast?q=$cityName&units=metric&appid=$apiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> forecasts = data['list'] ?? [];

        final Map<String, ForecastDay> dailyForecasts = {};
        for (var forecast in forecasts) {
          final day = DateTime.fromMillisecondsSinceEpoch(
            (forecast['dt'] ?? 0) * 1000,
          );
          final dayKey = day.toString().split(' ')[0];

          if (!dailyForecasts.containsKey(dayKey)) {
            dailyForecasts[dayKey] = ForecastDay.fromJson(forecast);
          }
        }

        return dailyForecasts.values.toList().take(5).toList();
      } else {
        throw Exception('Error loading forecast');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
