import 'package:flutter/foundation.dart';
import 'package:openbible/models/strongs.dart';
import 'package:openbible/repositories/strong_repository.dart';

class StrongProvider extends ChangeNotifier {
  final StrongRepository _repo = StrongRepository();

  bool _isLoading = false;
  String? _error;
  StrongsEntry? _selectedEntry;
  List<StrongsEntry> _searchResults = [];
  List<StrongsMapping> _verseMappings = [];
  List<StrongsOccurrence> _occurrences = [];
  int _occurrenceCount = 0;
  String _lastQuery = '';

  bool get isLoading => _isLoading;
  String? get error => _error;
  StrongsEntry? get selectedEntry => _selectedEntry;
  List<StrongsEntry> get searchResults => _searchResults;
  List<StrongsMapping> get verseMappings => _verseMappings;
  List<StrongsOccurrence> get occurrences => _occurrences;
  int get occurrenceCount => _occurrenceCount;
  String get lastQuery => _lastQuery;

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      _lastQuery = '';
      notifyListeners();
      return;
    }
    _isLoading = true;
    _lastQuery = query;
    _error = null;
    notifyListeners();

    try {
      _searchResults = await _repo.search(query);
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadById(String strongsId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedEntry = await _repo.getById(strongsId);
      if (_selectedEntry != null) {
        _occurrences = await _repo.getOccurrences(strongsId);
        _occurrenceCount = await _repo.getOccurrenceCount(strongsId);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMappingsForVerse(
    int bookId,
    int chapter,
    int verse,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _verseMappings = await _repo.getMappingsForVerse(bookId, chapter, verse);
    } catch (e) {
      _error = e.toString();
      _verseMappings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _selectedEntry = null;
    _searchResults = [];
    _verseMappings = [];
    _occurrences = [];
    _occurrenceCount = 0;
    _error = null;
    notifyListeners();
  }
}
