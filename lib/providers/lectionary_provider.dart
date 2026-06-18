import 'package:flutter/foundation.dart';
import 'package:openbible/models/lectionary.dart';
import 'package:openbible/repositories/lectionary_repository.dart';

class LectionaryProvider extends ChangeNotifier {
  final LectionaryRepository _repo = LectionaryRepository();

  bool _isLoading = false;
  String? _error;

  List<EotcReading> _eotcReadings = [];
  List<EotcSeason> _eotcSeasons = [];
  MekaneDay? _mekaneDay;
  List<MekaneReading> _mekaneReadings = [];
  List<MekaneDay> _mekaneDaysByYear = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<EotcReading> get eotcReadings => _eotcReadings;
  List<EotcSeason> get eotcSeasons => _eotcSeasons;
  MekaneDay? get mekaneDay => _mekaneDay;
  List<MekaneReading> get mekaneReadings => _mekaneReadings;
  List<MekaneDay> get mekaneDaysByYear => _mekaneDaysByYear;

  Future<void> loadEotcReadings(int month, int day) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _eotcReadings = await _repo.getEotcReadings(month, day);
    } catch (e) {
      _error = e.toString();
      _eotcReadings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEotcSeasons() async {
    try {
      _eotcSeasons = await _repo.getEotcSeasons();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadMekaneDay(int year, int routeDay) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _mekaneDay = await _repo.getMekaneDay(year, routeDay);
      if (_mekaneDay != null) {
        _mekaneReadings = await _repo.getMekaneReadings(_mekaneDay!.id);
      }
    } catch (e) {
      _error = e.toString();
      _mekaneDay = null;
      _mekaneReadings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMekaneDaysByYear(int year) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _mekaneDaysByYear = await _repo.getMekaneDaysByYear(year);
    } catch (e) {
      _error = e.toString();
      _mekaneDaysByYear = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMekaneToday(int dayOfYear) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _mekaneDay = await _repo.getMekaneDayByDayOfYear(dayOfYear);
      if (_mekaneDay != null) {
        _mekaneReadings = await _repo.getMekaneReadings(_mekaneDay!.id);
      }
    } catch (e) {
      _error = e.toString();
      _mekaneDay = null;
      _mekaneReadings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _eotcReadings = [];
    _mekaneDay = null;
    _mekaneReadings = [];
    _error = null;
    notifyListeners();
  }
}
