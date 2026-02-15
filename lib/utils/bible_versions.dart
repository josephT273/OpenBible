class BibleVersion {
  final String id;
  final String name;
  final String description;
  final String language;
  final String file;
  final String coverImage;

  BibleVersion({
    required this.id,
    required this.name,
    required this.description,
    required this.language,
    required this.file,
    required this.coverImage,
  });

  factory BibleVersion.fromJson(Map<String, dynamic> json) {
    return BibleVersion(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      language: json['language'],
      file: json['file'],
      coverImage: json['cover_image'],
    );
  }
}
