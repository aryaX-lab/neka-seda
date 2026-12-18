import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SearchProvider>();
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: false,
          onChanged: sp.setQuery,
          decoration: const InputDecoration(
            hintText: 'جستجوی آهنگ، خواننده یا ژانر...',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search),
          ),
          style: const TextStyle(fontSize: 16),
        ),
      ),
      body: sp.query.trim().isEmpty
          ? const Center(
              child: Text('برای جستجو تایپ کنید.',
                  style: TextStyle(color: Colors.grey)),
            )
          : sp.results.isEmpty
              ? const Center(child: Text('نتیجه‌ای یافت نشد.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: sp.results.length,
                  itemBuilder: (_, i) => SongTile(
                    song: sp.results[i],
                    indexInContext: i,
                    contextList: sp.results,
                  ),
                ),
    );
  }
}