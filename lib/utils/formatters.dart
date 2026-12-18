class Formatters {
  static String duration(int ms) {
    final total = ms ~/ 1000;
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String dur(Duration d) => duration(d.inMilliseconds);
}