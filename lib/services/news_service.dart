import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class NewsService {
  final String _apiKey = '28f8fddbbcaa4214a1e17dcda5b028d6';
  final String _baseUrl = 'https://newsapi.org/v2';

  Future<List<Article>> fetchTopHeadlines({
    String country = 'us',
    String category = 'general',
    String? query,
  }) async {
    final Uri uri = Uri.parse('$_baseUrl/top-headlines').replace(
      queryParameters: {
        'country': country,
        'category': category,
        'apiKey': _apiKey,
        if (query != null && query.isNotEmpty) 'q': query,
      },
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == 'ok') {
          final List<dynamic> articlesJson = data['articles'];
          return articlesJson.map((json) => Article.fromJson(json)).toList();
        } else {
          throw Exception(data['message'] ?? 'Failed to load news');
        }
      } else {
        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error connecting to API: $e');
    }
  }
}