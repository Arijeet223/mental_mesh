class MoodModel {
  final String moodId;
  final String userId;
  final int mood;
  final String moodLabel;
  final String? context;
  final double meshScore;
  final String timestamp;

  MoodModel({
    required this.moodId,
    required this.userId,
    required this.mood,
    required this.moodLabel,
    this.context,
    required this.meshScore,
    required this.timestamp,
  });

  factory MoodModel.fromJson(Map<String, dynamic> json) {
    return MoodModel(
      moodId: json['mood_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      mood: json['mood'] as int? ?? 3,
      moodLabel: json['mood_label'] as String? ?? 'neutral',
      context: json['context'] as String?,
      meshScore: (json['mesh_score'] as num?)?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'mood_id': moodId,
        'user_id': userId,
        'mood': mood,
        'mood_label': moodLabel,
        'context': context,
        'mesh_score': meshScore,
        'timestamp': timestamp,
      };
}
