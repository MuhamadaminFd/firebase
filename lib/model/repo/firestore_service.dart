import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/weather_model.dart';
import '../data/notification_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  // ============ WEATHER OPERATIONS ============

  Future<void> saveCurrentWeather(Weather weather) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('weather')
          .doc('current')
          .set(weather.toJson());
    } catch (e) {
      throw Exception('Error saving weather: $e');
    }
  }

  Future<Weather?> getCurrentWeather() async {
    if (_userId.isEmpty) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('weather')
          .doc('current')
          .get();

      if (doc.exists) {
        return Weather.fromFirestore(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting weather: $e');
    }
  }

  Future<void> addFavoriteCity(Weather weather) async {
    if (_userId.isEmpty) return;

    try {
      final weatherData = weather.toJson();
      weatherData['isFavorite'] = true;

      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_cities')
          .doc(weather.city)
          .set(weatherData);
    } catch (e) {
      throw Exception('Error adding to favorites: $e');
    }
  }

  Future<void> removeFavoriteCity(String cityName) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_cities')
          .doc(cityName)
          .delete();
    } catch (e) {
      throw Exception('Error removing from favorites: $e');
    }
  }

  Future<List<Weather>> getFavoriteCities() async {
    if (_userId.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('favorite_cities')
          .get();

      return snapshot.docs
          .map((doc) => Weather.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error getting favorite cities: $e');
    }
  }

  Future<List<Weather>> getWeatherHistory() async {
    if (_userId.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('weather_history')
          .orderBy('timestamp', descending: true)
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => Weather.fromFirestore(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error getting history: $e');
    }
  }

  Future<void> addToHistory(Weather weather) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('weather_history')
          .doc('${weather.city}_${DateTime.now().millisecondsSinceEpoch}')
          .set(weather.toJson());
    } catch (e) {
      throw Exception('Error adding to history: $e');
    }
  }

  // ============ NOTIFICATION OPERATIONS ============

  Future<void> saveNotification(WeatherNotification notification) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      throw Exception('Error saving notification: $e');
    }
  }

  Future<List<WeatherNotification>> getNotifications() async {
    if (_userId.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('notifications')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WeatherNotification.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error getting notifications: $e');
    }
  }

  Stream<List<WeatherNotification>> getUnreadNotificationsStream() {
    if (_userId.isEmpty) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(_userId)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WeatherNotification.fromJson(doc.data()))
            .toList());
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Error updating notification: $e');
    }
  }

  Future<void> saveNotificationSettings(
    bool enableTemperatureAlerts,
    bool enableWindAlerts,
    bool enableRainAlerts,
    double tempThreshold,
    double windThreshold,
  ) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore.collection('users').doc(_userId).update({
        'notificationSettings': {
          'enableTemperatureAlerts': enableTemperatureAlerts,
          'enableWindAlerts': enableWindAlerts,
          'enableRainAlerts': enableRainAlerts,
          'tempThreshold': tempThreshold,
          'windThreshold': windThreshold,
          'updatedAt': DateTime.now().toIso8601String(),
        }
      });
    } catch (e) {
      throw Exception('Error saving settings: $e');
    }
  }

  Future<Map<String, dynamic>> getNotificationSettings() async {
    if (_userId.isEmpty) return {};

    try {
      final doc = await _firestore.collection('users').doc(_userId).get();
      return doc.data()?['notificationSettings'] ?? {};
    } catch (e) {
      throw Exception('Error getting settings: $e');
    }
  }

  Future<void> saveFCMToken(String token) async {
    if (_userId.isEmpty) return;

    try {
      await _firestore.collection('users').doc(_userId).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'lastTokenUpdate': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error saving FCM token: $e');
    }
  }
}
