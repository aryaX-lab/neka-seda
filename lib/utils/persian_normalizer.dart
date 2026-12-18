class PersianNormalizer {
  static String normalize(String text) {
    return text
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('\u200C', '') // Remove ZWNJ (half-space)
        .replaceAll(RegExp(r'[\u064B-\u065F]'), ''); // Remove diacritics
  }
}