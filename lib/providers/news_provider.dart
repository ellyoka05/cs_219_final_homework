import 'package:flutter/foundation.dart';
import '../models/article_model.dart';
import '../services/news_service.dart';

class NewsProvider with ChangeNotifier {
  final NewsService _newsService = NewsService();

  List<Article> _articles = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _selectedCategory = 'General';

  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;

  final List<String> categories = [
    'Business',
    'Entertainment',
    'General',
    'Health'
  ];

  NewsProvider() {
    fetchNews();
  }

  void updateCategorySelection(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchNews({String? query}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _articles = await _newsService.fetchTopHeadlines(
        category: _selectedCategory.toLowerCase(),
        query: query,
      );
    } catch (e) {
      _errorMessage = e.toString();
      _articles = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchNews(String query) async {
    if (query.isEmpty) {
      fetchNews();
    } else {
      await fetchNews(query: query);
    }
  }
}