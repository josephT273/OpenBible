class StrongsEntry {
  final String id;
  final String? lemma;
  final String? xlit;
  final String? pron;
  final String? derivation;
  final String? strongsDef;
  final String? kjvDef;

  bool get isHebrew => id.startsWith('H');
  bool get isGreek => id.startsWith('G');
  String get language => isHebrew ? 'Hebrew' : 'Greek';

  StrongsEntry({
    required this.id,
    this.lemma,
    this.xlit,
    this.pron,
    this.derivation,
    this.strongsDef,
    this.kjvDef,
  });

  factory StrongsEntry.fromMap(Map<String, dynamic> map) {
    return StrongsEntry(
      id: map['id'] as String,
      lemma: map['lemma'] as String?,
      xlit: map['xlit'] as String?,
      pron: map['pron'] as String?,
      derivation: map['derivation'] as String?,
      strongsDef: map['strongs_def'] as String?,
      kjvDef: map['kjv_def'] as String?,
    );
  }
}

class StrongsMapping {
  final String reference;
  final int wordIndex;
  final String strongsId;
  final int? bookId;
  final int? chapter;
  final int? verse;

  StrongsMapping({
    required this.reference,
    required this.wordIndex,
    required this.strongsId,
    this.bookId,
    this.chapter,
    this.verse,
  });

  factory StrongsMapping.fromMap(Map<String, dynamic> map) {
    return StrongsMapping(
      reference: map['reference'] as String,
      wordIndex: (map['word_index'] as num).toInt(),
      strongsId: map['strongs_id'] as String,
      bookId: map['book_id'] as int?,
      chapter: map['chapter'] as int?,
      verse: map['verse'] as int?,
    );
  }
}

class StrongsOccurrence {
  final String reference;
  final int wordIndex;
  final int? bookId;
  final int? chapter;
  final int? verse;

  StrongsOccurrence({
    required this.reference,
    required this.wordIndex,
    this.bookId,
    this.chapter,
    this.verse,
  });

  factory StrongsOccurrence.fromMap(Map<String, dynamic> map) {
    final ref = map['reference'] as String;
    final parts = ref.split(':');
    int? bId, ch, vs;
    if (parts.length == 3) {
      bId = int.tryParse(parts[0]);
      ch = int.tryParse(parts[1]);
      vs = int.tryParse(parts[2]);
    }
    return StrongsOccurrence(
      reference: ref,
      wordIndex: (map['word_index'] as num).toInt(),
      bookId: map['book_id'] as int? ?? bId,
      chapter: map['chapter'] as int? ?? ch,
      verse: map['verse'] as int? ?? vs,
    );
  }
}
