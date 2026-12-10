/// Represents an entry in the local WeatherNow notification history.
class WeatherNotificationItem {
  final String id;
  final String category;
  final String title;
  final String body;
  final DateTime timestamp;

  const WeatherNotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory WeatherNotificationItem.fromJson(Map<String, dynamic> json) {
    return WeatherNotificationItem(
      id: (json['id'] as String?) ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      category: (json['category'] as String?) ?? 'FORECAST',
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
