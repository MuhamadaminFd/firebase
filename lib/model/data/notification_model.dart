class WeatherNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String? weatherType;
  final String? city;
  final double? temperature;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? scheduledTime;
  final bool isActive;

  WeatherNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    this.weatherType,
    this.city,
    this.temperature,
    this.isRead = false,
    required this.createdAt,
    this.scheduledTime,
    this.isActive = true,
  });

  factory WeatherNotification.fromJson(Map<String, dynamic> json) {
    return WeatherNotification(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      weatherType: json['weatherType'],
      city: json['city'],
      temperature: json['temperature'],
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      scheduledTime: json['scheduledTime'] != null
          ? DateTime.parse(json['scheduledTime'])
          : null,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'weatherType': weatherType,
      'city': city,
      'temperature': temperature,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
      'scheduledTime': scheduledTime?.toIso8601String(),
      'isActive': isActive,
    };
  }
}
