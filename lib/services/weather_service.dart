import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../model/weaher_model.dart';
import 'package:http/http.dart' as http;

class WeatherService {
static const BASE_URL = "https://api.openweathermap.org/data/2.5/weather";
  final String apiKey;

  WeatherService(this.apiKey);

  Future<Weather> getWeather(String citName) async {
    final respose = await http.get(Uri.parse('$BASE_URL?q=$citName&appid=$apiKey&units=metric'));
  
    if (respose.statusCode==200) {
      return Weather.fromJson(jsonDecode(respose.body));
    }else {
      throw Exception('failed to loadweather data');
    }
  }

  Future<String> getCurrentCity() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    //fetch location
      Position position  = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);


      String? city = placemarks[0].locality;

      return city ?? "";
  }


}