import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  TextEditingController searchController = TextEditingController();
  List articles = [];
  bool isLoading = false;
  bool noResults = false;
  Timer? _debounce;

  final String apiKey = '718d146765c34fad86fd2fcac72dffcb';

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  }

  Future<void> fetchNews(String query) async {
    if (query.isEmpty) {
      setState(() {
        articles = [];
        noResults = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      noResults = false;
    });

    final url =
        'https://newsapi.org/v2/everything?q=$query&apiKey=$apiKey';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        articles = data['articles'];
        noResults = articles.isEmpty;
        isLoading = false;
      });
      _animationController.forward(from: 0);
    } else {
      setState(() {
        articles = [];
        noResults = true;
        isLoading = false;
      });
    }
  }

  _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchNews(query);
    });
  }

  Future<void> _refreshNews() async {
    await fetchNews(searchController.text);
  }

  Widget _buildNewsCard(dynamic article, int index) {
    final animation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animationController, curve: Interval(0.1 * index, 1.0, curve: Curves.easeOut)));

    return SlideTransition(
      position: animation,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      DetailsScreen(article: article as Map<String, dynamic>)));
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: (article['urlToImage'] ?? article['title']).toString(),
                child: article['urlToImage'] != null
                    ? ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(20)),
                        child: Image.network(
                          article['urlToImage'],
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 80),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(article['title'] ?? 'No Title',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      article['description'] ?? 'No Description',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounce?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _animationController.forward();
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Search News'),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                  ]),
              child: TextField(
                controller: searchController,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                    hintText: 'Search for news...',
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
            const SizedBox(height: 16),
            isLoading
                ? const Expanded(child: Center(child: CircularProgressIndicator()))
                : noResults
                    ? const Expanded(
                        child: Center(child: Text('No results found')),
                      )
                    : Expanded(
                        child: RefreshIndicator(
                          onRefresh: _refreshNews,
                          child: ListView.builder(
                            itemCount: articles.length,
                            itemBuilder: (_, index) =>
                                _buildNewsCard(articles[index], index),
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}
