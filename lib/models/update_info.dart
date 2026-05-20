class UpdateInfo {
  final String id;
  final String version;
  final String releaseNotes;
  final String fileHash;
  final String downloadUrl;
  final String platform;
  final DateTime createdAt;

  UpdateInfo({
    required this.id,
    required this.version,
    required this.releaseNotes,
    required this.fileHash,
    required this.downloadUrl,
    required this.platform,
    required this.createdAt,
  });

  factory UpdateInfo.fromJson(Map<String, dynamic> json) {
    return UpdateInfo(
      id: json['id'],
      version: json['version'],
      releaseNotes: json['releaseNotes'],
      fileHash: json['fileHash'],
      downloadUrl: json['downloadUrl'],
      platform: json['platform'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
