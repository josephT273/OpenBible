class DatabaseAsset {
  final String name;
  final String url;
  final int size;
  final String? sha256;

  const DatabaseAsset({
    required this.name,
    required this.url,
    required this.size,
    this.sha256,
  });

  static String? parseSha256(dynamic raw) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;
    if (str.toLowerCase().startsWith('sha256:')) {
      final hash = str.substring(7).trim().toLowerCase();
      return hash.isEmpty ? null : hash;
    }
    return str.toLowerCase();
  }

  factory DatabaseAsset.fromJson(Map<String, dynamic> json) {
    return DatabaseAsset(
      name: json['name'] as String,
      url: json['url'] as String,
      size: json['size'] as int,
      sha256: parseSha256(json['sha256'] ?? json['digest']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'url': url,
    'size': size,
    if (sha256 != null) 'sha256': sha256,
  };
}
