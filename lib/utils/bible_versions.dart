class BibleVersion {
  final String id;
  final String name;
  final String description;
  final String language;
  final String file;
  final String coverImage;
  final String copyrightStatement;
  final String url;

  BibleVersion({
    required this.id,
    required this.name,
    required this.description,
    required this.language,
    required this.file,
    required this.coverImage,
    this.copyrightStatement = '',
    this.url = '',
  });

  factory BibleVersion.fromJson(Map<String, dynamic> json) {
    return BibleVersion(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      language: json['language'],
      file: json['file'],
      coverImage: json['cover_image'],
      copyrightStatement: json['copyright_statement'] ?? '',
      url: json['url'] ?? '',
    );
  }

  String get attributionText {
    if (copyrightStatement.isNotEmpty) return copyrightStatement;
    if (description.isNotEmpty) {
      return description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '').trim();
    }
    return '';
  }

  String get shortAttribution {
    final attr = attributionText;
    if (attr.length <= 80) return attr;
    return '${attr.substring(0, 80)}…';
  }
}
