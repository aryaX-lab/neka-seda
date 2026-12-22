class FaNum {
  static const _latin = ['0','1','2','3','4','5','6','7','8','9'];
  static const _persian = ['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];

  static String fa(String input) {
    for (var i = 0; i < 10; i++) {
      input = input.replaceAll(_latin[i], _persian[i]);
    }
    return input;
  }

  static String duration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    String pad(int n) => n.toString().padLeft(2, '0');
    final raw = h > 0 ? '$h:${pad(m)}:${pad(s)}' : '$m:${pad(s)}';
    return fa(raw);
  }

  static String count(int n) => fa(n.toString());
  static String percent(int p) => '${fa(p.toString())}٪';
}

class Formatters {
  static String duration(dynamic value) {
    if (value is int) return FaNum.duration(Duration(milliseconds: value));
    if (value is Duration) return FaNum.duration(value);
    return '۰:۰۰';
  }
  static String dur(Duration d) => FaNum.duration(d);
}