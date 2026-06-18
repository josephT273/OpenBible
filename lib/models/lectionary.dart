class EotcSeason {
  final int id;
  final String? name;
  final String? season;

  EotcSeason({required this.id, this.name, this.season});

  factory EotcSeason.fromMap(Map<String, dynamic> map) {
    return EotcSeason(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String?,
      season: map['season'] as String?,
    );
  }
}

class EotcDay {
  final int id;
  final int monthIndex;
  final int day;

  EotcDay({
    required this.id,
    required this.monthIndex,
    required this.day,
  });

  factory EotcDay.fromMap(Map<String, dynamic> map) {
    return EotcDay(
      id: (map['id'] as num).toInt(),
      monthIndex: (map['month_index'] as num).toInt(),
      day: (map['day'] as num).toInt(),
    );
  }
}

class EotcReading {
  final int dayId;
  final String slot;
  final String? section;
  final String? category;
  final int bookId;
  final int chapter;
  final int verseStart;
  final int? verseEnd;

  EotcReading({
    required this.dayId,
    required this.slot,
    this.section,
    this.category,
    required this.bookId,
    required this.chapter,
    required this.verseStart,
    this.verseEnd,
  });

  factory EotcReading.fromMap(Map<String, dynamic> map) {
    return EotcReading(
      dayId: (map['day_id'] as num).toInt(),
      slot: map['slot'] as String,
      section: map['section'] as String?,
      category: map['category'] as String?,
      bookId: (map['book_id'] as num).toInt(),
      chapter: (map['chapter'] as num).toInt(),
      verseStart: (map['verse_start'] as num).toInt(),
      verseEnd: map['verse_end'] as int?,
    );
  }
}

class MekaneDay {
  final int id;
  final int year;
  final int routeDay;
  final int dayOfYear;
  final int? cycle;
  final String? color;
  final String? nameEng;
  final String? themeEng;
  final String? prayerEng;
  final String? nameAmh;
  final String? themeAmh;
  final String? prayerAmh;
  final String? studyQuestionsEng;
  final String? studyQuestionsAmh;

  MekaneDay({
    required this.id,
    required this.year,
    required this.routeDay,
    required this.dayOfYear,
    this.cycle,
    this.color,
    this.nameEng,
    this.themeEng,
    this.prayerEng,
    this.nameAmh,
    this.themeAmh,
    this.prayerAmh,
    this.studyQuestionsEng,
    this.studyQuestionsAmh,
  });

  factory MekaneDay.fromMap(Map<String, dynamic> map) {
    return MekaneDay(
      id: (map['id'] as num).toInt(),
      year: (map['year'] as num).toInt(),
      routeDay: (map['route_day'] as num).toInt(),
      dayOfYear: (map['day_of_year'] as num).toInt(),
      cycle: map['cycle'] as int?,
      color: map['color'] as String?,
      nameEng: map['name_eng'] as String?,
      themeEng: map['theme_eng'] as String?,
      prayerEng: map['prayer_eng'] as String?,
      nameAmh: map['name_amh'] as String?,
      themeAmh: map['theme_amh'] as String?,
      prayerAmh: map['prayer_amh'] as String?,
      studyQuestionsEng: map['study_questions_eng'] as String?,
      studyQuestionsAmh: map['study_questions_amh'] as String?,
    );
  }
}

class MekaneReading {
  final int dayId;
  final int position;
  final String? section;
  final String reference;
  final String? bookCode;
  final String? bookTitle;
  final int? bookId;
  final int? chapter;
  final int? verseStart;
  final int? verseEnd;

  MekaneReading({
    required this.dayId,
    required this.position,
    this.section,
    required this.reference,
    this.bookCode,
    this.bookTitle,
    this.bookId,
    this.chapter,
    this.verseStart,
    this.verseEnd,
  });

  factory MekaneReading.fromMap(Map<String, dynamic> map) {
    return MekaneReading(
      dayId: (map['day_id'] as num).toInt(),
      position: (map['position'] as num).toInt(),
      section: map['section'] as String?,
      reference: map['reference'] as String,
      bookCode: map['book_code'] as String?,
      bookTitle: map['book_title'] as String?,
      bookId: map['book_id'] as int?,
      chapter: map['chapter'] as int?,
      verseStart: map['verse_start'] as int?,
      verseEnd: map['verse_end'] as int?,
    );
  }
}
