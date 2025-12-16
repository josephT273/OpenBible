import 'package:drift/drift.dart';

class VerseBookmark implements Insertable<VerseBookmark> {
  int? id; // Local DB ID
  int? remoteId; // Supabase ID
  String verseText;
  String verseReference;
  String book;
  int chapter;
  int verse;
  DateTime dateAdded;
  String? note; // Optional personal note
  bool isFavorite;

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
  });

  Map<String, dynamic> toJson() => {
        'id': remoteId, // Send remoteId to Supabase
        'verseText': verseText,
        'verseReference': verseReference,
        'book': book,
        'chapter': chapter,
        'verse': verse,
        'dateAdded': dateAdded.toIso8601String(),
        'note': note,
        'isFavorite': isFavorite,
      };

  factory VerseBookmark.fromJson(Map<String, dynamic> json) => VerseBookmark(
        id: json['localId'], // local id is not part of remote json
        remoteId: json['id'],
        verseText: json['verseText'],
        verseReference: json['verseReference'],
        book: json['book'],
        chapter: json['chapter'],
        verse: json['verse'],
        dateAdded: DateTime.parse(json['dateAdded']),
        note: json['note'],
        isFavorite: json['isFavorite'] ?? false,
      );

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
    return map;
  }
}
