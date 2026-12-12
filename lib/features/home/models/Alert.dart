class Alert {
  final String id;
  final int severity;
  final String title;
  final String summary;
  final String reasoning;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const Alert({
    required this.id,
    required this.severity,
    required this.title,
    required this.summary,
    required this.reasoning,
    required this.isRead,
    required this.createdAt,
    required this.expiresAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'].toString(),
      severity: json['severity'] ?? 0,
      title: json['title'] ?? '',
      summary: json['summary'] ?? '',
      reasoning: json['reasoning'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
    );
  }
}