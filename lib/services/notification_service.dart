import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uuid/uuid.dart';
import '../model/repo/firestore_service.dart';
import '../model/data/notification_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirestoreService _firestoreService = FirestoreService();
  final uuid = const Uuid();

  NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  Future<void> initialize() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInit =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(initSettings);

    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _firestoreService.saveFCMToken(token);
      }

      FirebaseMessaging.onMessage.listen(_handleMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
    }
  }

  Future<void> _handleMessage(RemoteMessage message) async {
    final notification = WeatherNotification(
      id: uuid.v4(),
      userId: '',
      title: message.notification?.title ?? 'Weather Alert',
      message: message.notification?.body ?? '',
      weatherType: message.data['weatherType'],
      city: message.data['city'],
      temperature: message.data['temperature'] != null
          ? double.tryParse(message.data['temperature'])
          : null,
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _firestoreService.saveNotification(notification);
    await _showLocalNotification(
      message.notification?.title ?? 'Weather Alert',
      message.notification?.body ?? '',
    );
  }

  Future<void> _showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'weather_channel',
      'Weather Notifications',
      channelDescription: 'Notifications about weather changes',
      importance: Importance.max,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
    );
  }

  Future<void> sendWeatherAlert(
    String title,
    String message, {
    String? weatherType,
    String? city,
    double? temperature,
  }) async {
    final notification = WeatherNotification(
      id: uuid.v4(),
      userId: '',
      title: title,
      message: message,
      weatherType: weatherType,
      city: city,
      temperature: temperature,
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _firestoreService.saveNotification(notification);
    await _showLocalNotification(title, message);
  }

  Future<void> sendTemperatureAlert(
    String city,
    double temperature,
    double threshold,
  ) async {
    final title = 'Temperature Alert';
    final message =
        'In $city, temperature is $temperature°C! Threshold exceeded $threshold°C';

    await sendWeatherAlert(
      title,
      message,
      weatherType: 'temperature',
      city: city,
      temperature: temperature,
    );
  }

  Future<void> sendWindAlert(String city, double windSpeed) async {
    final title = 'Windy Weather';
    final message = 'In $city, strong wind $windSpeed m/s';

    await sendWeatherAlert(
      title,
      message,
      weatherType: 'wind',
      city: city,
    );
  }

  Future<void> sendRainAlert(String city) async {
    final title = 'Rain Alert';
    final message = 'Rain expected in $city';

    await sendWeatherAlert(
      title,
      message,
      weatherType: 'rain',
      city: city,
    );
  }
}
