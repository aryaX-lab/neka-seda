import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../core/theme/app_theme.dart';
class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerProvider>();
    final q = p.queue;
    return Scaffold(
      appBar: AppBar(title: const Text('صف پخش')),
      body: q.isEmpty ? const Center(child: Text('صف خالی است.')) : ReorderableListView.builder(
        itemCount: q.length,
        onReorderItem: (o, n) => p.reorder(o, n),
        itemBuilder: (c, i) {
          final s = q[i];
          final cur = p.currentSong?.id == s.id;
          return ListTile(key: ValueKey('q${s.id}$i'), leading: Icon(cur ? Icons.play_arrow_rounded : Icons.drag_handle_rounded, color: cur ? AppTheme.amberVivid : null), title: Text(s.title), subtitle: Text(s.artist), trailing: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => p.removeAt(i)), onTap: () => p.playAt(i));
        },
      ),
    );
  }
}