class PersianNormalizer {
  static String normalize(String text) {
    var t = text.toLowerCase();
    t = t.replaceAll('ي', 'ی').replaceAll('ك', 'ک');
    t = t.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا');
    t = t.replaceAll('\u200C', ' ');
    t = t.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t;
  }
}