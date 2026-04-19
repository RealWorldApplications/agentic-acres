import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class EnvironmentDataService {
  final String _apiKey;

  EnvironmentDataService() : _apiKey = dotenv.env['ENVIRONMENT_API_KEY'] ?? '' {
    if (_apiKey.isEmpty) {
      // We don't throw immediately so the app doesn't crash during demo,
      // but in production this should be enforced.
      print('Warning: No ENVIRONMENT_API_KEY set in .env file.');
    }
  }

  /// Fetches local environmental data using OpenWeatherMap.
  Future<String> fetchEnvironmentalContext(String location) async {
    try {
      if (_apiKey.isEmpty) {
        return "Default assumption: Hardiness Zone 8b, temperate climate, average historical low 15°F.";
      }

      final encodedLocation = Uri.encodeComponent(location);
      final uri = Uri.parse('https://api.openweathermap.org/data/2.5/weather?q=$encodedLocation&appid=$_apiKey&units=metric');
      final response = await http.get(uri);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final temp = data['main']['temp'];
        final tempMin = data['main']['temp_min'];
        final tempMax = data['main']['temp_max'];
        final humidity = data['main']['humidity'];
        final weatherDesc = data['weather'][0]['description'];
        
        return "Hyperlocal Environmental Data: Current Temperature: ${temp}°C (Low: ${tempMin}°C, High: ${tempMax}°C), Humidity: $humidity%, Conditions: $weatherDesc.";
      } else {
        print('OpenWeatherMap Error: ${response.statusCode} - ${response.body}');
        return "Environmental data temporarily unavailable. Please infer the Plant Hardiness Zone strictly based on the provided location.";
      }
    } catch (e) {
      return "Error fetching environmental data: $e";
    }
  }
}
