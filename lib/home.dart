import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> _imagesFuture;

  @override
  void initState() {
    super.initState();
    _imagesFuture = _fetchImages();
  }

  Future<List<Map<String, dynamic>>> _fetchImages() async {
    final url = Uri.parse('https://picsum.photos/v2/list?page=1&limit=10');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final List<dynamic> data = jsonDecode(resp.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load images');
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).size.width * 0.04; // proportional padding

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _imagesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final images = snapshot.data ?? [];
          return ListView.separated(
            padding: EdgeInsets.symmetric(vertical: padding),
            itemCount: images.length,
            separatorBuilder: (_, __) => SizedBox(height: padding),
            itemBuilder: (context, index) {
              final item = images[index];
              final author = item['author'] ?? 'Unknown';
              final width = item['width'] ?? 500;
              final height = item['height'] ?? 500;
              final id = item['id'];
              final aspectRatio = width / height;

              final screenWidth = MediaQuery.of(context).size.width;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: aspectRatio,
                        child: Image.network(
                          'https://picsum.photos/id/$id/${screenWidth.toInt()}/${(screenWidth / aspectRatio).toInt()}',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.network(
                            item['download_url'],
                            fit: BoxFit.cover,
                          ),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      author,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600, // Semi-Bold
                        fontSize: 16,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: $id • ${width}x$height',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w400, // Regular
                        fontSize: 13,
                        color: Color(0xFF555555),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
