import 'package:drift/drift.dart';

class VerseBookmark implements Insertable<VerseBookmark> {
  int? id;
  int? remoteId;
  String verseText;
  String verseReference;
  String book;
  int chapter;
  int verse;
  DateTime dateAdded;
  String? note;
  bool isFavorite;
  int? color; // stored as ARGB int

  VerseBookmark({
    this.id,
    this.remoteId,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.dateAdded,
    this.note,
    this.isFavorite = false,
    this.color,
  });

  Map<String, dynamic> toJson() => {
    'localId': id,
    'id': remoteId,
    'verseText': verseText,
    'verseReference': verseReference,
    'book': book,
    'chapter': chapter,
    'verse': verse,
    'dateAdded': dateAdded.toIso8601String(),
    'note': note,
    'isFavorite': isFavorite,
    'color': color,
  };

  factory VerseBookmark.fromJson(Map<String, dynamic> json) => VerseBookmark(
    id: _asInt(json['localId']),
    remoteId: _asInt(json['id']),
    verseText: json['verseText']?.toString() ?? '',
    verseReference: json['verseReference']?.toString() ?? '',
    book: json['book']?.toString() ?? '',
    chapter: _asInt(json['chapter']) ?? 0,
    verse: _asInt(json['verse']) ?? 0,
    dateAdded:
        DateTime.tryParse(json['dateAdded']?.toString() ?? '') ??
        DateTime.now(),
    note: json['note']?.toString(),
    isFavorite:
        json['isFavorite'] == true ||
        json['isFavorite']?.toString() == 'true',
    color: _asInt(json['color']),
  );

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  VerseBookmark copyWith({
    int? id,
    int? remoteId,
    String? verseText,
    String? verseReference,
    String? book,
    int? chapter,
    int? verse,
    DateTime? dateAdded,
    String? note,
    bool? isFavorite,
    int? color,
  }) {
    return VerseBookmark(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      verseText: verseText ?? this.verseText,
      verseReference: verseReference ?? this.verseReference,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
      dateAdded: dateAdded ?? this.dateAdded,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerseBookmark &&
        other.verseReference == verseReference &&
        other.verseText == verseText;
  }

  @override
  int get hashCode => verseReference.hashCode ^ verseText.hashCode;

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable(id);
    }
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable(remoteId);
    }
    map['verse_text'] = Variable(verseText);
    map['verse_reference'] = Variable(verseReference);
    map['book'] = Variable(book);
    map['chapter'] = Variable(chapter);
    map['verse'] = Variable(verse);
    map['date_added'] = Variable(dateAdded);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable(note);
    }
    map['is_favorite'] = Variable(isFavorite);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable(color);
    }
    return map;
  }
}
