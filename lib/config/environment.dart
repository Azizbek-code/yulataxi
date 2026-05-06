import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'https://yulla.uz';
  static String get wsBaseUrl => dotenv.env['WS_BASE_URL'] ?? 'wss://yulla.uz';
  static String get googleMapsApiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
}
