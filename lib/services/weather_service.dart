import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Paste your OpenWeatherMap API key here
  final String apiKey = '739f36224b39713c56f529a918964937';

  Future<Map<String, dynamic>?> getWeather(double lat, double lon) async {
    try {
      // The "units=metric" part ensures you get Celsius!
      final url = 'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&units=metric&appid=$apiKey';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}