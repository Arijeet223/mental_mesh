import 'dart:convert' show jsonEncode;

class MeshNodeModel {
  final String nodeId;
  final String userId;
  final String emotion;
  final String trigger;
  final double weight;

  MeshNodeModel({
    required this.nodeId,
    required this.userId,
    required this.emotion,
    required this.trigger,
    required this.weight,
  });

  factory MeshNodeModel.fromJson(Map<String, dynamic> json) {
    return MeshNodeModel(
      nodeId: json['node_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      emotion: json['emotion'] as String? ?? 'neutral',
      trigger: json['trigger'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'node_id': nodeId,
        'user_id': userId,
        'emotion': emotion,
        'trigger': trigger,
        'weight': weight,
      };
}

class MeshGraph {
  final List<Map<String, dynamic>> nodes;
  final List<Map<String, dynamic>> links;

  MeshGraph({required this.nodes, required this.links});

  factory MeshGraph.fromJson(Map<String, dynamic> json) {
    return MeshGraph(
      nodes: ((json['nodes'] as List?) ?? [])
          .cast<Map<String, dynamic>>(),
      links: ((json['links'] as List?) ?? [])
          .cast<Map<String, dynamic>>(),
    );
  }

  String toJsonString() => jsonEncode({'nodes': nodes, 'links': links});
}
