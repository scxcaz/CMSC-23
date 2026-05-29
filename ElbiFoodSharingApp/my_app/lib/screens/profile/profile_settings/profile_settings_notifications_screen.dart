import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/profile_provider.dart';
import '../widgets/profile/base_profile_layout.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  late bool _notifyMatches;
  late bool _notifyReminders;
  late double _radiusKm;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(context, listen: false);
    _notifyMatches = profile.notifyNewMatches;
    _notifyReminders = profile.notifyPickupReminders;
    _radiusKm = profile.discoveryRadiusKm.toDouble();
  }

  void _saveSettings() {
    final profile = Provider.of<ProfileProvider>(context, listen: false);
    profile.saveNotificationSettings(
      notifyNewMatches: _notifyMatches,
      notifyPickupReminders: _notifyReminders,
      discoveryRadiusKm: _radiusKm.toInt(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BaseProfileLayout(
          title: 'Notification Settings',
          showBackButton: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Control how you receive alerts for new pantry matches and pickup reminders.',
                style: TextStyle(fontSize: 15, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('New matching item alerts'),
                subtitle: const Text('Receive alerts when pantry items match your interests.'),
                value: _notifyMatches,
                onChanged: (value) {
                  setState(() => _notifyMatches = value);
                  _saveSettings();
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Pickup reminders'),
                subtitle: const Text('Receive reminders for items you reserved for pickup.'),
                value: _notifyReminders,
                onChanged: (value) {
                  setState(() => _notifyReminders = value);
                  _saveSettings();
                },
              ),
              const Divider(height: 1),
              const SizedBox(height: 24),
              const Text(
                'Search radius',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Notify me for matching pantries within ${_radiusKm.toInt()} km',
                style: const TextStyle(color: Colors.black54),
              ),
              Slider(
                value: _radiusKm,
                min: 5,
                max: 50,
                divisions: 9,
                label: '${_radiusKm.toInt()} km',
                onChanged: (value) {
                  setState(() => _radiusKm = value);
                },
                onChangeEnd: (_) => _saveSettings(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
