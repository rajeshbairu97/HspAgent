import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({Key? key}) : super(key: key);

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final List<News> _newsList = [];
  bool _isLoading = true;
  int _retryCount = 0;

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _getNews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'News',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, size: 32),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF009869),
              Color(0xFF40b793),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingIndicator();
    }

    if (_newsList.isEmpty) {
      return _buildEmptyState();
    }

    return _buildNewsList();
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No News Found',
        style: TextStyle(
          fontSize: 18,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildNewsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _newsList.length,
      itemBuilder: (context, index) {
        return _buildNewsItem(_newsList[index], index);
      },
    );
  }

  Widget _buildNewsItem(News news, int index) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Container(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // News Image with Date Badge - Use Stack for positioning
            Stack(
              children: [
                _buildNewsImage(),
                _buildDateBadge(news.issueDate?.date ?? ''),
              ],
            ),

            // Headline
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Text(
                news.headline,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Subject
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
              child: Text(
                news.subject,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                  height: 1.4,
                ),
                textAlign: TextAlign.justify,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsImage() {
    return Container(
      width: double.infinity,
      height: 200,
      color: const Color(0xFF8F8F8F),
      child: Image.asset(
        'assets/images/news_dummy_image.png', // Changed to .jpg
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print('❌ [NewsScreen] Error loading image: $error');
          return Container(
            color: const Color(0xFF8F8F8F),
            child: const Icon(
              Icons.article_outlined,
              size: 64,
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateBadge(String dateString) {
    // Extract date part (first 10 characters) as in Kotlin
    final formattedDate = dateString.length >= 10 ? dateString.substring(0, 10) : dateString;

    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          formattedDate,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
  Future<void> _getNews() async {
    print('🔹 [NewsScreen] Fetching news data');

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _makeApiCallWithRetry();
      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      print('🔍 [NewsScreen] Raw API response: $cleanedResponse');

      final jsonResponse = json.decode(cleanedResponse);
      final newsResponse = NewsResponse.fromJson(jsonResponse);

      print('📊 [NewsScreen] API response code: ${newsResponse.code}');

      if (newsResponse.code == 200) {
        if (newsResponse.newsList.isNotEmpty) {
          print('✅ [NewsScreen] News data loaded successfully. Count: ${newsResponse.newsList.length}');
          setState(() {
            _newsList.clear();
            _newsList.addAll(newsResponse.newsList);
            _isLoading = false;
          });
        } else {
          print('⚠️ [NewsScreen] No news found');
          _showSnackBar('No News Found');
          setState(() {
            _isLoading = false;
          });
        }
      } else if (newsResponse.code == 195) {
        print('🔄 [NewsScreen] Retry required, code: 195');
        _handleRetry();
      } else {
        print('❌ [NewsScreen] API call failed with code: ${newsResponse.code}');
        _showSnackBar('Failed to load news');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [NewsScreen] Error fetching news: $e');
      _showSnackBar('Failed to load news');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<http.Response> _makeApiCallWithRetry() async {
    const maxRetries = 3;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print('🔹 [NewsScreen] API call attempt $attempt');

        final response = await http.get(
          Uri.parse('${_baseUrl}getNews.php'),
        );

        print('📊 [NewsScreen] API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          return response;
        }

        print('❌ [NewsScreen] API call failed with status: ${response.statusCode}');
      } catch (e) {
        print('❌ [NewsScreen] API call error on attempt $attempt: $e');
      }

      if (attempt < maxRetries) {
        print('🔄 [NewsScreen] Retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw Exception('Failed to fetch news after $maxRetries attempts');
  }

  void _handleRetry() {
    if (_retryCount < 3) {
      print('🔄 [NewsScreen] Retrying news fetch, attempt: ${_retryCount + 1}');
      _retryCount++;
      _getNews();
    } else {
      print('❌ [NewsScreen] Max retry attempts reached');
      _showSnackBar('Server Taking Longer Time');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('Failed') ? Colors.red : const Color(0xFF009869),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Safe parsing methods
  int _parseInt(dynamic value) {
    try {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    } catch (e) {
      print('❌ [NewsScreen] Error parsing int: $e, value: $value');
      return 0;
    }
  }

  String _parseString(dynamic value) {
    try {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    } catch (e) {
      print('❌ [NewsScreen] Error parsing string: $e, value: $value');
      return '';
    }
  }
}

// Data Models
class NewsResponse {
  final int code;
  final List<News> newsList;

  NewsResponse({
    required this.code,
    required this.newsList,
  });

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    return NewsResponse(
      code: _parseInt(json['code']),
      newsList: (json['NewsList'] as List? ?? [])
          .map((item) => News.fromJson(item))
          .toList(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class News {
  final int newsId;
  final String headline;
  final String subject;
  final ShiftTime? issueDate;
  final ShiftTime? validUpto;

  News({
    required this.newsId,
    required this.headline,
    required this.subject,
    this.issueDate,
    this.validUpto,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      newsId: _parseInt(json['NewsId']),
      headline: _parseString(json['Headline']),
      subject: _parseString(json['Subject']),
      issueDate: json['IssueDate'] != null ? ShiftTime.fromJson(json['IssueDate']) : null,
      validUpto: json['ValidUpto'] != null ? ShiftTime.fromJson(json['ValidUpto']) : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}

class ShiftTime {
  final String date;
  final int timezoneType;
  final String timezone;

  ShiftTime({
    required this.date,
    required this.timezoneType,
    required this.timezone,
  });

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: _parseString(json['date']),
      timezoneType: _parseInt(json['timezone_type']),
      timezone: _parseString(json['timezone']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}