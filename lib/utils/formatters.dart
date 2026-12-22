export '../core/utils/formatters.dart' show FaNum;
class Formatters {
  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String toPersianDigits(String input) {
    const latin = ['0','1','2','3','4','5','6','7','8','9'];
    const persian = ['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'];
    var result = input;
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(latin[i], persian[i]);
    }
    return result;
  }

  static String dur(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    final raw = h > 0 ? '$h:${_pad(m)}:${_pad(s)}' : '$m:${_pad(s)}';
    return toPersianDigits(raw);
  }

  // overload: هم Duration و هم int (میلی‌ثانیه) قبول می‌کند
  static String duration(dynamic value) {
    if (value is int) return dur(Duration(milliseconds: value));
    if (value is Duration) return dur(value);
    return '۰:۰۰';
  }
}