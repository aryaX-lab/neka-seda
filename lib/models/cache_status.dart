/// Per-song offline cache state.
enum CacheStatus { notCached, downloading, cached, failed }

class CacheEntry {
  final String songId;
  final CacheStatus status;
  final String? filePath;
  final int sizeBytes;
  final DateTime lastAccess;

  const CacheEntry({
    required this.songId,
    required this.status,
    this.filePath,
    this.sizeBytes = 0,
    required this.lastAccess,
  });

  factory CacheEntry.fromMap(Map<String, dynamic> map) {
    final st = (map['status'] ?? 'notCached').toString();
    return CacheEntry(
      songId: (map['songId'] ?? '').toString(),
      status: CacheStatus.values.firstWhere(
        (e) => e.name == st,
        orElse: () => CacheStatus.notCached,
      ),
      filePath: map['filePath']?.toString(),
      sizeBytes: (map['sizeBytes'] is num)
          ? (map['sizeBytes'] as num).toInt()
          : int.tryParse('${map['sizeBytes']}') ?? 0,
      lastAccess: DateTime.tryParse('${map['lastAccess']}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'songId': songId,
      'status': status.name,
      'filePath': filePath,
      'sizeBytes': sizeBytes,
      'lastAccess': lastAccess.toIso8601String(),
    };
  }

  CacheEntry copyWith({
    CacheStatus? status,
    String? filePath,
    int? sizeBytes,
    DateTime? lastAccess,
  }) {
    return CacheEntry(
      songId: songId,
      status: status ?? this.status,
      filePath: filePath ?? this.filePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      lastAccess: lastAccess ?? this.lastAccess,
    );
  }
}