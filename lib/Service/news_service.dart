import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  static const String apiKey = 'YOUR_API_KEY_HERE';
  static const String baseUrl = 'https://newsapi.org/v2';

  // Get top headlines by category
  static Future<List<dynamic>> getTopHeadlines(String category) async {
    final url =
        '$baseUrl/top-headlines?country=us&category=$category&apiKey=$apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['articles'];
    } else {
      throw Exception('Failed to load news');
    }
  }
}
