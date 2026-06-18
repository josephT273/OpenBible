class DatabaseAsset {
  final String name;
  final String url;
  final int size;

  const DatabaseAsset({
    required this.name,
    required this.url,
    required this.size,
  });

  factory DatabaseAsset.fromJson(Map<String, dynamic> json) {
    return DatabaseAsset(
      name: json['name'] as String,
      url: json['url'] as String,
      size: json['size'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'url': url,
        'size': size,
      };
}
