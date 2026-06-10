import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/viewmodel/notification_viewmodel.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late NotificationBloc _notificationBloc;
  bool _enableTemperatureAlerts = true;
  bool _enableWindAlerts = true;
  bool _enableRainAlerts = true;
  double _tempThreshold = -5.0;
  double _windThreshold = 15.0;

  @override
  void initState() {
    super.initState();
    _notificationBloc = NotificationBloc();
    _notificationBloc.add(LoadNotificationsEvent());
    _notificationBloc.add(LoadNotificationSettingsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationBloc>.value(
      value: _notificationBloc,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            backgroundColor: Colors.blue,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Notifications'),
                Tab(text: 'Settings'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildNotificationsTab(),
              _buildSettingsTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state is NotificationLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is NotificationsLoaded) {
          if (state.notifications.isEmpty) {
            return const Center(
              child: Text('No notifications yet'),
            );
          }
          return ListView.builder(
            itemCount: state.notifications.length,
            itemBuilder: (context, index) {
              final notification = state.notifications[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getWeatherTypeColor(notification.weatherType),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getWeatherTypeIcon(notification.weatherType),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    notification.title,
                    style: TextStyle(
                      fontWeight: notification.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(notification.message),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(notification.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  trailing: notification.isRead
                      ? null
                      : const Icon(
                          Icons.circle,
                          color: Colors.blue,
                          size: 12,
                        ),
                  onTap: () {
                    if (!notification.isRead) {
                      context.read<NotificationBloc>().add(
                            MarkAsReadEvent(notification.id),
                          );
                    }
                  },
                ),
              );
            },
          );
        } else if (state is NotificationError) {
          return Center(
            child: Text('Error: ${state.message}'),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildSettingsTab() {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state is NotificationSettingsLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alert Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      CheckboxListTile(
                        title: const Text('Temperature Alerts'),
                        subtitle:
                            const Text('Get alerts for extreme temperatures'),
                        value: _enableTemperatureAlerts,
                        onChanged: (value) {
                          setState(() {
                            _enableTemperatureAlerts = value ?? false;
                          });
                        },
                      ),
                      if (_enableTemperatureAlerts)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Temperature Threshold:'),
                                  Text('${_tempThreshold.toStringAsFixed(1)}°C'),
                                ],
                              ),
                              Slider(
                                value: _tempThreshold,
                                min: -40,
                                max: 50,
                                onChanged: (value) {
                                  setState(() {
                                    _tempThreshold = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      CheckboxListTile(
                        title: const Text('Wind Alerts'),
                        subtitle: const Text('Get alerts for strong winds'),
                        value: _enableWindAlerts,
                        onChanged: (value) {
                          setState(() {
                            _enableWindAlerts = value ?? false;
                          });
                        },
                      ),
                      if (_enableWindAlerts)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Wind Threshold:'),
                                  Text('${_windThreshold.toStringAsFixed(1)} m/s'),
                                ],
                              ),
                              Slider(
                                value: _windThreshold,
                                min: 0,
                                max: 50,
                                onChanged: (value) {
                                  setState(() {
                                    _windThreshold = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: CheckboxListTile(
                    title: const Text('Rain Alerts'),
                    subtitle: const Text('Get alerts for rain'),
                    value: _enableRainAlerts,
                    onChanged: (value) {
                      setState(() {
                        _enableRainAlerts = value ?? false;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveSettings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Save Settings',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  void _saveSettings() {
    context.read<NotificationBloc>().add(
          SaveNotificationSettingsEvent(
            enableTemperatureAlerts: _enableTemperatureAlerts,
            enableWindAlerts: _enableWindAlerts,
            enableRainAlerts: _enableRainAlerts,
            tempThreshold: _tempThreshold,
            windThreshold: _windThreshold,
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved successfully')),
    );
  }

  Color _getWeatherTypeColor(String? type) {
    switch (type) {
      case 'temperature':
        return Colors.orange;
      case 'wind':
        return Colors.lightBlue;
      case 'rain':
        return Colors.cyan;
      default:
        return Colors.blue;
    }
  }

  IconData _getWeatherTypeIcon(String? type) {
    switch (type) {
      case 'temperature':
        return Icons.thermostat;
      case 'wind':
        return Icons.air;
      case 'rain':
        return Icons.cloud_queue;
      default:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inHours == 0) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inDays == 0) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  void dispose() {
    _notificationBloc.close();
    super.dispose();
  }
}
