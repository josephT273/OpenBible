import 'package:flutter/foundation.dart';
import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/repositories/cross_reference_repository.dart';

class CrossReferenceProvider extends ChangeNotifier {
  final CrossReferenceRepository _repo = CrossReferenceRepository();

  bool _isLoading = false;
  String? _error;
  CrossReference? _currentRef;

  bool get isLoading => _isLoading;
  String? get error => _error;
  CrossReference? get currentRef => _currentRef;

  Future<void> loadForVerse(int bookId, int chapter, int verse) async {
    _isLoading = true;
    _error = null;
    _currentRef = null;
    notifyListeners();

    try {
      _currentRef = await _repo.getForVerse(bookId, chapter, verse);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _currentRef = null;
    _error = null;
    notifyListeners();
  }
}
