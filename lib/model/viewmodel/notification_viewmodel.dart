import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/notification_model.dart';
import '../repo/firestore_service.dart';
import '../../services/notification_service.dart';

abstract class NotificationEvent {}

class LoadNotificationsEvent extends NotificationEvent {}

class MarkAsReadEvent extends NotificationEvent {
  final String notificationId;
  MarkAsReadEvent(this.notificationId);
}

class SaveNotificationSettingsEvent extends NotificationEvent {
  final bool enableTemperatureAlerts;
  final bool enableWindAlerts;
  final bool enableRainAlerts;
  final double tempThreshold;
  final double windThreshold;

  SaveNotificationSettingsEvent({
    required this.enableTemperatureAlerts,
    required this.enableWindAlerts,
    required this.enableRainAlerts,
    required this.tempThreshold,
    required this.windThreshold,
  });
}

class LoadNotificationSettingsEvent extends NotificationEvent {}

class SendWeatherAlertEvent extends NotificationEvent {
  final String title;
  final String message;
  final String? weatherType;
  final String? city;
  final double? temperature;

  SendWeatherAlertEvent({
    required this.title,
    required this.message,
    this.weatherType,
    this.city,
    this.temperature,
  });
}

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationsLoaded extends NotificationState {
  final List<WeatherNotification> notifications;
  final int unreadCount;

  NotificationsLoaded(this.notifications)
      : unreadCount = notifications.where((n) => !n.isRead).length;
}

class NotificationSettingsLoaded extends NotificationState {
  final Map<String, dynamic> settings;
  NotificationSettingsLoaded(this.settings);
}

class NotificationSent extends NotificationState {}

class NotificationError extends NotificationState {
  final String message;
  NotificationError(this.message);
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();

  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<SaveNotificationSettingsEvent>(_onSaveSettings);
    on<LoadNotificationSettingsEvent>(_onLoadSettings);
    on<SendWeatherAlertEvent>(_onSendAlert);
  }

  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final notifications = await _firestoreService.getNotifications();
      emit(NotificationsLoaded(notifications));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _firestoreService.markNotificationAsRead(event.notificationId);
      add(LoadNotificationsEvent());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onSaveSettings(
    SaveNotificationSettingsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _firestoreService.saveNotificationSettings(
        event.enableTemperatureAlerts,
        event.enableWindAlerts,
        event.enableRainAlerts,
        event.tempThreshold,
        event.windThreshold,
      );
      add(LoadNotificationSettingsEvent());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onLoadSettings(
    LoadNotificationSettingsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final settings = await _firestoreService.getNotificationSettings();
      emit(NotificationSettingsLoaded(settings));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onSendAlert(
    SendWeatherAlertEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationService.sendWeatherAlert(
        event.title,
        event.message,
        weatherType: event.weatherType,
        city: event.city,
        temperature: event.temperature,
      );
      emit(NotificationSent());
      add(LoadNotificationsEvent());
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }
}
