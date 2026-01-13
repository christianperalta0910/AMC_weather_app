import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  late Future<Weather> weatherFuture;

  @override
  void initState() {
    super.initState();
    // Default city: Narvacan
    weatherFuture = WeatherService.getWeather('Narvacan');
  }

  void _searchWeather() {
    final String city = _cityController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a city')),
      );
      return;
    }
    setState(() {
      weatherFuture = WeatherService.getWeather(city);
    });
  }

  // Helper to get weather icons based on description
  IconData _getWeatherIcon(String description) {
    description = description.toLowerCase();
    if (description.contains('cloud')) return Icons.cloud_queue_rounded;
    if (description.contains('rain')) return Icons.umbrella_rounded;
    if (description.contains('clear')) return Icons.wb_sunny_rounded;
    if (description.contains('thunder')) return Icons.thunderstorm_rounded;
    return Icons.wb_cloudy_rounded;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('WEATHER FORECAST',
            style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.w900, color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF29B6F6), // Deep Sky Blue
              Color(0xFF81D4FA), // Light Sky Blue
              Color(0xFFE1F5FE), // Horizon White
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 110, 24, 24),
          child: Column(
            children: [
              // --- SEARCH BAR ---
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.4)),
                ),
                child: TextField(
                  controller: _cityController,
                  style: const TextStyle(color: Color(0xFF01579B), fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Search city...',
                    hintStyle: TextStyle(color: Colors.blue[900]?.withOpacity(0.4)),
                    prefixIcon: const Icon(Icons.location_on_rounded, color: Color(0xFF01579B)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onSubmitted: (_) => _searchWeather(),
                ),
              ),

              const SizedBox(height: 30),

              FutureBuilder<Weather>(
                future: weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 100),
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildErrorWidget();
                  }

                  if (snapshot.hasData) {
                    final weather = snapshot.data!;
                    return Column(
                      children: [
                        // --- MAIN WEATHER DISPLAY ---
                        Icon(
                          _getWeatherIcon(weather.description),
                          size: 100,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          weather.city.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            shadows: [Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '${weather.temperature.toStringAsFixed(1)}°',
                          style: TextStyle(
                            fontSize: 110,
                            fontWeight: FontWeight.w200,
                            color: Colors.blue[900],
                          ),
                        ),
                        Text(
                          weather.description.toUpperCase(),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue[800],
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),

                        const SizedBox(height: 40),

                        // --- DETAILS CARD ---
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white.withOpacity(0.5)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildDetailItem(Icons.water_drop_rounded, "HUMIDITY", "${weather.humidity}%"),
                              Container(width: 1, height: 40, color: Colors.blue[200]), // Divider
                              _buildDetailItem(Icons.air_rounded, "WIND", "${weather.windSpeed} m/s"),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue[800], size: 28),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.blue[900]?.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
        Text(value, style: TextStyle(color: Colors.blue[900], fontSize: 18, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 40),
          SizedBox(height: 10),
          Text(
            "City not found.\nPlease check spelling.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}