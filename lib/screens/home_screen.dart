import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/core.dart';
import '../services/core.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/cover_image.dart';
import '../widgets/ui.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final catalog = context.read<CatalogProvider>();
      final player = context.read<PlayerProvider>();
      await catalog.loadEverything();
      if (player.currentSong == null) {
        await player.resume(catalog.allSongs);
      }
    });
  }

  // رنگ اختصاصی هر سبک (متنوع ولی هماهنگ با برند)
  static const Map<String, Color> _genreColors = {
    'shotti': AppTheme.gold,
    'takdast': Color(0xFF2E9E8F),
    'hamasi': Color(0xFFD96C4F),
    'jaddei': Color(0xFF7FB069),
    'remix': Color(0xFFB57EDC),
  };

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final s = Theme.of(context).colorScheme;
    final recent = lib.recentSongs.take(6).toList();
    final unread = NotificationCenter.unread();

    return AppShell(
      index: 0,
      child: RefreshIndicator(
        color: AppTheme.gold,
        onRefresh: () => catalog.loadEverything(force: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // ───────── هدر ─────────
            AppBar(
              title: Text(
                'نکا صدا',
                style: TextStyle(
                  fontFamily: GoogleFonts.lalezar().fontFamily,
                  fontSize: 26,
                  color: AppTheme.gold,
                ),
              ),
              actions: [
                _headerAction(
                  icon: Icons.notifications_none_rounded,
                  badge: unread,
                  onTap: () => Navigator.pushNamed(context, '/notifications'),
                ),
                _headerAction(
                  icon: Icons.local_gas_station_rounded,
                  onTap: () => Navigator.pushNamed(context, '/driving'),
                ),
                _headerAction(
                  icon: Icons.tune_rounded,
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
              ],
            ),

            // ───────── کارت خوش‌آمد ─────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: AppTheme.hero(s),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.teal.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.goldLight.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset('assets/icon.png', width: 66, height: 66),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'به نکا صدا خوش آمدید',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'وجود شما امسه افتخاره',
                          style: TextStyle(
                            color: AppTheme.cream.withValues(alpha: 0.95),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          player.currentSong != null
                              ? 'در حال پخش: ${player.currentSong!.title} 🎶'
                              : 'با نکا صدا، موسیقی مازنی همیشه تو جیبته 🎵',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.06, end: 0, curve: Curves.easeOutBack),

            // ───────── خطای شبکه ─────────
            if (catalog.error != null && catalog.artists.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 42, color: s.error),
                    const SizedBox(height: 10),
                    Text(catalog.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => catalog.loadEverything(force: true),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
              ),

            // ───────── هنرمندان ─────────
            _sectionHeader('هنرمندان', onAll: () => Navigator.pushNamed(context, '/artists')),
            SizedBox(
              height: 148,
              child: catalog.artists.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: catalog.isLoading
                            ? const CircularProgressIndicator(color: AppTheme.gold)
                            : Text('هنرمندی یافت نشد', style: TextStyle(color: s.onSurfaceVariant)),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: catalog.artists.length,
                      itemBuilder: (c, i) {
                        final a = catalog.artists[i];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/artist_details', arguments: a.id),
                          child: Container(
                            width: 106,
                            margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [AppTheme.gold, AppTheme.teal],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.gold.withValues(alpha: 0.35),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: CoverImage(
                                    url: a.absolutePhotoUrl(catalog.baseUrl),
                                    size: 86,
                                    radius: 43,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  a.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // ───────── سبک‌ها ─────────
            _sectionHeader('سبک‌ها'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppConstants.genreLabels.entries.map((e) {
                  final color = _genreColors[e.key] ?? AppTheme.gold;
                  final count = catalog.byGenre(e.key).length;
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/genre', arguments: e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.08)],
                        ),
                        border: Border.all(color: color.withValues(alpha: 0.55)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.music_note_rounded, color: color, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            e.value,
                            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '($count)',
                            style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ).animate().fadeIn(duration: 400.ms),

            // ───────── اخیراً پخش‌شده ─────────
            if (recent.isNotEmpty) ...[
              _sectionHeader('اخیراً پخش‌شده'),
              ...recent.asMap().entries.map(
                    (e) => SongTile(song: e.value, index: e.key, queue: recent),
                  ),
            ],

            // ───────── دسترسی سریع ─────────
            _sectionHeader('دسترسی سریع'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _quickAction(
                    icon: Icons.favorite_rounded,
                    label: 'علاقه‌مندی‌ها',
                    color: Colors.redAccent,
                    onTap: () {
                      Navigator.pushNamed(context, '/library');
                    },
                  ),
                  const SizedBox(width: 12),
                  _quickAction(
                    icon: Icons.download_rounded,
                    label: 'دانلودها',
                    color: AppTheme.teal,
                    onTap: () => Navigator.pushNamed(context, '/downloads'),
                  ),
                  const SizedBox(width: 12),
                  _quickAction(
                    icon: Icons.insights_rounded,
                    label: 'آمار من',
                    color: AppTheme.gold,
                    onTap: () => Navigator.pushNamed(context, '/stats'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: const LinearGradient(colors: [AppTheme.gold, AppTheme.teal]),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          if (onAll != null)
            TextButton(
              onPressed: onAll,
              child: const Text('مشاهده همه', style: TextStyle(color: AppTheme.gold)),
            ),
        ],
      ),
    );
  }

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: Icon(icon, color: AppTheme.gold),
          onPressed: onTap,
        ),
        if (badge > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
              ),
            ),
          ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: color.withValues(alpha: 0.12),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}