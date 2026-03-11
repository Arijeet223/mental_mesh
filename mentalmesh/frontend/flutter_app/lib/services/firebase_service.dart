import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Flutter-side Firebase service — Firestore + Auth
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  /// Returns true only when Firebase has been initialized with real config
  bool get _ready => Firebase.apps.isNotEmpty;

  FirebaseFirestore? get _db => _ready ? FirebaseFirestore.instance : null;
  FirebaseAuth? get _auth => _ready ? FirebaseAuth.instance : null;

  // ── Auth ───────────────────────────────────────────────────────────────────

  String getCurrentUserId() =>
      _auth?.currentUser?.uid ?? 'demo_user_priya';

  Future<String> signInAnonymously() async {
    if (_auth == null) return 'demo_user_priya';
    final cred = await _auth!.signInAnonymously();
    return cred.user?.uid ?? 'demo_user_priya';
  }

  // ── Mesh Score (real-time) ─────────────────────────────────────────────────

  Stream<double> meshScoreStream(String userId) {
    final db = _db;
    if (db == null) return Stream.value(74.5);
    return db.collection('users').doc(userId).snapshots().map(
          (snap) => (snap.data()?['mesh_score'] as num?)?.toDouble() ?? 0.0,
        );
  }

  // ── Journals (real-time) ───────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> journalsStream(String userId) {
    final db = _db;
    if (db == null) return Stream.value(_demoJournals);
    return db
        .collection('journals')
        .where('user_id', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => <String, dynamic>{'journal_id': d.id, ...d.data()})
            .toList());
  }

  // ── Mood Logs ──────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getMoodHistory(String userId,
      {int days = 7}) async {
    final db = _db;
    if (db == null) return _demoMoodLogs;
    final since = Timestamp.fromDate(
        DateTime.now().subtract(Duration(days: days)));
    final snap = await db
        .collection('mood_logs')
        .where('user_id', isEqualTo: userId)
        .where('timestamp', isGreaterThan: since)
        .orderBy('timestamp')
        .get();
    return snap.docs
        .map((d) => <String, dynamic>{'mood_id': d.id, ...d.data()})
        .toList();
  }

  // ── Support Messages ───────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> supportMessagesStream(String userId) {
    final db = _db;
    if (db == null) return Stream.value([]);
    return db
        .collection('support_messages')
        .where('receiver', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => <String, dynamic>{'message_id': d.id, ...d.data()})
            .toList());
  }

  // ── Demo fallback data ─────────────────────────────────────────────────────

  static final List<Map<String, dynamic>> _demoJournals = [
    {
      'journal_id': 'j1',
      'user_id': 'demo_user_priya',
      'text': 'Today felt really overwhelming. Work deadlines piling up.',
      'emotion': 'anxiety',
      'sentiment_score': -0.6,
      'intensity': 0.8,
      'triggers': ['work stress'],
      'mira_response': 'I hear you — deadlines can feel crushing. 💜',
      'timestamp': '2026-03-07T10:00:00',
    },
    {
      'journal_id': 'j2',
      'user_id': 'demo_user_priya',
      'text': 'Had a breakthrough conversation with my friend. Feeling lighter.',
      'emotion': 'joy',
      'sentiment_score': 0.7,
      'intensity': 0.6,
      'triggers': <String>[],
      'mira_response': 'That warmth from connection is so real. ✨',
      'timestamp': '2026-03-06T20:00:00',
    },
  ];

  static final List<Map<String, dynamic>> _demoMoodLogs = [
    {'mood_id': 'm1', 'mood': 2, 'mood_label': 'sad', 'context': 'rough Monday'},
    {'mood_id': 'm2', 'mood': 3, 'mood_label': 'neutral', 'context': ''},
    {'mood_id': 'm3', 'mood': 4, 'mood_label': 'good', 'context': 'called a friend'},
  ];
}
