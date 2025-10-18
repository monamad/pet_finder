import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cat.dart';

class ApiCalls {
  static const String baseUrl = 'https://api.thecatapi.com/v1';

  static http.Client _client = http.Client();

  static void setClient(http.Client client) {
    _client = client;
  }

  static void resetClient() {
    _client = http.Client();
  }

  static Future<List<Cat>> getCatBreeds() async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/breeds'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Cat.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cat breeds: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cat breeds: $e');
    }
  }
}
