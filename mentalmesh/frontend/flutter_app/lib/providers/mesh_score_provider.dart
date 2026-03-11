import '../services/api_service.dart';

/// Mesh Score state management provider
/// TODO: Convert to Riverpod StateNotifierProvider for reactive state
class MeshScoreProvider {
  double _score = 0.0;
  bool _isLoading = false;

  double get score => _score;
  bool get isLoading => _isLoading;

  Future<double> fetchScore(String userId) async {
    _isLoading = true;
    try {
      final data = await ApiService().getMeshScore(userId);
      _score = (data['mesh_score'] as num?)?.toDouble() ?? 0.0;
    } catch (_) {
      // Keep previous score on error
    } finally {
      _isLoading = false;
    }
    return _score;
  }

  void reset() => _score = 0.0;
}
