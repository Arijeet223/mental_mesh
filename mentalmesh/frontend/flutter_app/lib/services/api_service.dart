import 'dart:convert';
import 'package:http/http.dart' as http;

/// API service for MentalMesh backend (http://127.0.0.1:8000)
class ApiService {
  static const String _baseUrl = 'http://127.0.0.1:8000';

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // ── Journal ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> submitJournal(
      String userId, String text, {List<Map<String, String>>? history}) async {
    final Map<String, dynamic> body = {'user_id': userId, 'text': text};
    if (history != null && history.isNotEmpty) {
      body['history'] = history;
    }
    
    final res = await _client.post(
      Uri.parse('$_baseUrl/journal/'),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode != 200) throw Exception('Journal API error: ${res.body}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getJournals(String userId, {int limit = 20}) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/journal/$userId?limit=$limit'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Journals fetch error');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['journals'] as List<dynamic>;
  }

  // ── Mood ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> logMood(
      String userId, int mood, String? context) async {
    final res = await _client.post(
      Uri.parse('$_baseUrl/mood/'),
      headers: _headers,
      body: jsonEncode({
        'user_id': userId,
        'mood': mood,
        'context': context ?? '',
      }),
    );
    if (res.statusCode != 200) throw Exception('Mood API error: ${res.body}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getMoodHistory(String userId, {int days = 7}) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/mood/$userId?days=$days'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Mood history error');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['mood_logs'] as List<dynamic>;
  }

  // ── Mesh ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMesh(String userId) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/mesh/?user_id=$userId'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Mesh API error');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getMeshScore(String userId) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/mesh/score?user_id=$userId'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Mesh score error');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // ── Support ────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> sendSupportMessage(
      String sender, String receiver, String message) async {
    final res = await _client.post(
      Uri.parse('$_baseUrl/support/message'),
      headers: _headers,
      body: jsonEncode({
        'sender': sender,
        'receiver': receiver,
        'message': message,
      }),
    );
    if (res.statusCode != 200) throw Exception('Support message error');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> getSupportMessages(String userId) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/support/messages/$userId'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Support messages error');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['messages'] as List<dynamic>;
  }

  // ── Insights ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getWeeklyInsight(String userId) async {
    final res = await _client.get(
      Uri.parse('$_baseUrl/weekly-insight?user_id=$userId'),
      headers: _headers,
    );
    if (res.statusCode != 200) throw Exception('Insight error');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
