import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather_app/model/weaher_model.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late WeatherService _weatherService;
  Weather? _weather;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    final apiKey = dotenv.env['API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      _errorMessage = "API Key not found! Check your .env file.";
      _isLoading = false;
    } else {
      _weatherService = WeatherService(apiKey);
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    try {
      String cityName = await _weatherService.getCurrentCity();
      final weather = await _weatherService.getWeather(cityName);

      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching weather: $e");
      setState(() {
        _errorMessage = "Failed to fetch weather.";
        _isLoading = false;
      });
    }
  }

  String getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) return 'asset/sunny.json';

    switch (mainCondition.toLowerCase()) {
      case 'cloud':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'asset/cloud.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'asset/rain.json';
      case 'thunderstorm':
        return 'asset/storm.json';
      case 'clear':
        return 'asset/sunny.json';
      default:
        return 'asset/sunny.json';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _errorMessage != null
                ? Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 18),
                    textAlign: TextAlign.center,
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //cityname
                      Text(
                        _weather?.cityName ?? "Unknown city",
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 20),
                      
                      //animation
                      Lottie.asset(getWeatherAnimation(_weather?.mainCondition)),
                      const SizedBox(height: 20),
                      
                      //temp
                      Text(
                        "${_weather!.temperature.round()}°C",
                        style: const TextStyle(fontSize: 40),
                      ),
                      
                      //condtion
                      Text(_weather?.mainCondition ?? ""),
                    ],
                  ),
      ),
    );
  }
}
