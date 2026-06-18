import 'package:openbible/models/lectionary.dart';
import 'package:openbible/services/resource_service.dart';

class LectionaryRepository {
  final ResourceService _res = ResourceService();

  // ── EOTC (Ethiopian Orthodox) ──

  Future<List<EotcReading>> getEotcReadings(int month, int day) async {
    final results = await _res.query(
      'ethiopian_orthodox_lectionary.sqlite',
      '''SELECT r.* FROM readings r
         JOIN days d ON r.day_id = d.id
         WHERE d.month_index = ? AND d.day = ?
         ORDER BY r.slot, r.section''',
      [month, day],
    );
    return results.map((r) => EotcReading.fromMap(r)).toList();
  }

  Future<List<EotcSeason>> getEotcSeasons() async {
    final results = await _res.query(
      'ethiopian_orthodox_lectionary.sqlite',
      'SELECT * FROM seasons ORDER BY id',
    );
    return results.map((r) => EotcSeason.fromMap(r)).toList();
  }

  // ── EECMY (Mekane Yesus) ──

  Future<MekaneDay?> getMekaneDay(int year, int routeDay) async {
    final results = await _res.query(
      'mekane_eyesus_lectionary.sqlite',
      'SELECT * FROM days WHERE year = ? AND route_day = ?',
      [year, routeDay],
    );
    if (results.isEmpty) return null;
    return MekaneDay.fromMap(results.first);
  }

  Future<List<MekaneReading>> getMekaneReadings(int dayId) async {
    final results = await _res.query(
      'mekane_eyesus_lectionary.sqlite',
      'SELECT * FROM readings WHERE day_id = ? ORDER BY position',
      [dayId],
    );
    return results.map((r) => MekaneReading.fromMap(r)).toList();
  }

  Future<List<MekaneDay>> getMekaneDaysByYear(int year) async {
    final results = await _res.query(
      'mekane_eyesus_lectionary.sqlite',
      'SELECT * FROM days WHERE year = ? ORDER BY route_day',
      [year],
    );
    return results.map((r) => MekaneDay.fromMap(r)).toList();
  }

  Future<MekaneDay?> getMekaneDayByDayOfYear(int dayOfYear) async {
    final results = await _res.query(
      'mekane_eyesus_lectionary.sqlite',
      'SELECT * FROM days WHERE day_of_year = ? LIMIT 1',
      [dayOfYear],
    );
    if (results.isEmpty) return null;
    return MekaneDay.fromMap(results.first);
  }
}
