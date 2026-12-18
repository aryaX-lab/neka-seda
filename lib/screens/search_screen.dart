import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../utils/persian_normalizer.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final nq = PersianNormalizer.normalize(_query);
    final results = nq.isEmpty
        ? catalog.allSongs
        : catalog.allSongs.where((s) {
            final t = PersianNormalizer.normalize(s.title);
            final a = PersianNormalizer.normalize(s.artist);
            return t.contains(nq) || a.contains(nq);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('جستجو')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'جستجوی آهنگ یا هنرمند…',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('نتیجه‌ای یافت نشد.'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, i) => SongTile(
                        song: results[i], index: i, queue: results),
                  ),
          ),
        ],
      ),
    );
  }
}