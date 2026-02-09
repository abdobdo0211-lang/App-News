import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailsScreen extends StatelessWidget {
  final Map<String, dynamic> article;

  const DetailsScreen({super.key, required this.article});

  Future<void> _openUrl() async {
    final uri = Uri.parse(article['url'] ?? '');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              article['urlToImage'] ??
                  'https://via.placeholder.com/400x200',
              width: double.infinity,
              height: 240,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article['title'] ?? '',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    article['content'] ??
                        article['description'] ??
                        '',
                    style: TextStyle(
                        fontSize: 16, color: Colors.grey[800]),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _openUrl,
                    child: const Text("Read Full Article"),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
