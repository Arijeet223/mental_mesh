class JournalModel {
  final String journalId;
  final String userId;
  final String text;
  final String emotion;
  final double sentimentScore;
  final double intensity;
  final List<String> triggers;
  final String miraResponse;
  final String timestamp;

  JournalModel({
    required this.journalId,
    required this.userId,
    required this.text,
    required this.emotion,
    required this.sentimentScore,
    required this.intensity,
    required this.triggers,
    required this.miraResponse,
    required this.timestamp,
  });

  factory JournalModel.fromJson(Map<String, dynamic> json) {
    return JournalModel(
      journalId: json['journal_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      emotion: json['emotion'] as String? ?? 'neutral',
      sentimentScore: (json['sentiment_score'] as num?)?.toDouble() ?? 0.0,
      intensity: (json['intensity'] as num?)?.toDouble() ?? 0.5,
      triggers: ((json['triggers'] as List?)?.cast<String>()) ?? [],
      miraResponse: json['mira_response'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'journal_id': journalId,
        'user_id': userId,
        'text': text,
        'emotion': emotion,
        'sentiment_score': sentimentScore,
        'intensity': intensity,
        'triggers': triggers,
        'mira_response': miraResponse,
        'timestamp': timestamp,
      };
}
