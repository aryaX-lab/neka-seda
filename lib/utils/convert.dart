dynamic _deep(dynamic v) {
  if (v is Map) return v.map((k, val) => MapEntry(k.toString(), _deep(val)));
  if (v is List) return v.map(_deep).toList();
  return v;
}

Map<String, dynamic> asMap(dynamic value) {
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), _deep(v)));
  }
  return <String, dynamic>{};
}

List<Map<String, dynamic>> asMapList(dynamic value) {
  if (value is List) {
    return value.whereType<Map>().map(asMap).toList();
  }
  return <Map<String, dynamic>>[];
}