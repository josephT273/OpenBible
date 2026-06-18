import 'package:flutter/foundation.dart';
import 'package:openbible/models/commentary.dart';
import 'package:openbible/repositories/commentary_repository.dart';

class CommentaryProvider extends ChangeNotifier {
  final CommentaryRepository _repo = CommentaryRepository();

  bool _isLoading = false;
  String? _error;
  List<CommentaryEntry> _entries = [];
  List<Father> _fathers = [];
  List<CommentaryEntry> _searchResults = [];
  Set<String> _availableSources = {};

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<CommentaryEntry> get entries => _entries;
  List<Father> get fathers => _fathers;
  List<CommentaryEntry> get searchResults => _searchResults;
  Set<String> get availableSources => _availableSources;

  Future<void> loadForVerse(int bookId, int chapter, int verse) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _entries = await _repo.getForVerse(bookId, chapter, verse);
      _availableSources = _entries.map((e) => e.source ?? '').where((s) => s.isNotEmpty).toSet();
    } catch (e) {
      _error = e.toString();
      _entries = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFathers() async {
    try {
      _fathers = await _repo.getAllFathers();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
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

  void clear() {
    _entries = [];
    _searchResults = [];
    _availableSources = {};
    _error = null;
    notifyListeners();
  }
}
