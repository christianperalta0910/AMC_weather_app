import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather Model - fromJson', () {
    test('should create a valid Weather instance from a Manila API sample', () {
      // 1. Arrange: A realistic Manila sample from OpenWeatherMap API
      final Map<String, dynamic> jsonSample = {
        "coord": {"lon": 120.9822, "lat": 14.6042},
        "weather": [
          {
            "id": 803,
            "main": "Clouds",
            "description": "broken clouds",
            "icon": "04d"
          }
        ],
        "main": {
          "temp": 31.5,
          "feels_like": 35.2,
          "temp_min": 30.0,
          "temp_max": 33.0,
          "pressure": 1008,
          "humidity": 65
        },
        "visibility": 10000,
        "wind": {"speed": 4.12, "deg": 110},
        "clouds": {"all": 75},
        "dt": 1700000000,
        "sys": {
          "type": 1,
          "id": 7905,
          "country": "PH",
          "sunrise": 1699990000,
          "sunset": 1700030000
        },
        "timezone": 28800,
        "id": 1701668,
        "name": "Manila",
        "cod": 200
      };

      // 2. Act: Call the fromJson method
      final weather = Weather.fromJson(jsonSample);

      // 3. Assert: Verify the fields match your specific model requirements
      expect(weather.city, 'Manila');
      expect(weather.temperature, 31.5);
      expect(weather.description, 'broken clouds');
      expect(weather.humidity, 65);
      expect(weather.windSpeed, 4.12);
    });

    test('should handle integer values for temperature and windSpeed', () {
      // The API sometimes returns whole numbers (int) instead of doubles
      final Map<String, dynamic> jsonSample = {
        "name": "Manila",
        "main": {
          "temp": 30, // Integer
          "humidity": 70
        },
        "weather": [
          {"description": "clear sky"}
        ],
        "wind": {
          "speed": 5 // Integer
        }
      };

      final weather = Weather.fromJson(jsonSample);

      // Verify it handles the conversion to double correctly
      expect(weather.temperature, 30.0);
      expect(weather.windSpeed, 5.0);
    });
  });
}