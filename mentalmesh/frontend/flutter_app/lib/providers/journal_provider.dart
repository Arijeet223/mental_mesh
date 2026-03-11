import '../models/journal_model.dart';
import '../services/api_service.dart';

/// Journal state management provider
/// TODO: Convert to Riverpod AsyncNotifierProvider
class JournalProvider {
  List<JournalModel> _journals = [];
  bool _isLoading = false;

  List<JournalModel> get journals => _journals;
  bool get isLoading => _isLoading;

  Future<JournalModel?> submitJournal(String userId, String text) async {
    _isLoading = true;
    try {
      final response = await ApiService().submitJournal(userId, text);
      final journal = JournalModel.fromJson(response);
      _journals = [journal, ..._journals];
      return journal;
    } catch (_) {
      return null;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> loadJournals(String userId) async {
    _isLoading = true;
    try {
      final raw = await ApiService().getJournals(userId);
      _journals = raw
          .cast<Map<String, dynamic>>()
          .map(JournalModel.fromJson)
          .toList();
    } catch (_) {
      // Keep previous data on error
    } finally {
      _isLoading = false;
    }
  }

  void clear() => _journals = [];
}
