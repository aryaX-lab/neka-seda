import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/song_tile.dart';
import '../../widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/icons/app_icons.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final cat = context.watch<CatalogProvider>();
    final sp = context.watch<SearchProvider>();
    final res = cat.search(_q);
    return Scaffold(
      appBar: AppBar(title: const Text('جستجو')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextField(
          controller: _ctrl,
          onChanged: (v) => setState(() => _q = v),
          onSubmitted: (v) => sp.push(v),
          decoration: const InputDecoration(hintText: 'جستجوی آهنگ یا هنرمند...', prefixIcon: AppIcon('search', color: AppTheme.amberVivid)),
        )),
        if (_q.isEmpty && sp.history.isNotEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Wrap(spacing: 8, children: [
            ...sp.history.map((h) => ActionChip(label: Text(h), onPressed: () { _ctrl.text = h; setState(() => _q = h); sp.push(h); })),
            ActionChip(label: const Text('پاک کردن تاریخچه'), onPressed: sp.clear),
          ])),
        Expanded(child: _q.isEmpty
            ? const EmptyState(icon: Icons.search_rounded, text: 'برای جستجو تایپ کنید...')
            : res.isEmpty
                ? const EmptyState(icon: Icons.search_off_rounded, text: 'نتیجه‌ای یافت نشد.')
                : ListView(padding: const EdgeInsets.only(bottom: 170), children: res.map((s) => SongTile(song: s)).toList())),
      ]),
    );
  }
}