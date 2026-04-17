import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/notification_service.dart';
import 'package:true_mindsense/services/safety_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _box = Hive.box('mindSenseBox');

  // UI theme color
  static const teal = Color(0xFF0F9D8A);

  // Settings state
  bool _offlineOnly = false;
  bool _haptics = true;

  // Notifications state
  bool _dailyReminderEnabled = true;
  TimeOfDay _dailyReminderTime = const TimeOfDay(hour: 20, minute: 0);

  // Server address
  late final TextEditingController _serverController;

  @override
  void initState() {
    super.initState();

    _offlineOnly = (_box.get('offlineOnly') as bool?) ?? false;
    _haptics = (_box.get('haptics') as bool?) ?? true;

    final savedUrl = (_box.get('serverUrl') as String?) ?? 'http://10.0.2.2:8000';
    _serverController = TextEditingController(text: savedUrl);

    //Loading reminder settings and schedule if enabled
    _initDailyReminderFromHive();
  }

  Future<void> _initDailyReminderFromHive() async {
    _dailyReminderEnabled = (_box.get('dailyReminderEnabled') as bool?) ?? true;

    final hour = (_box.get('dailyReminderHour') as int?) ?? 20;
    final minute = (_box.get('dailyReminderMinute') as int?) ?? 0;
    _dailyReminderTime = TimeOfDay(hour: hour, minute: minute);

    // If enabled, ensuring that it’s scheduled
    if (_dailyReminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: _dailyReminderTime.hour,
        minute: _dailyReminderTime.minute,
      );
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggleDailyReminder(bool value) async {
    setState(() => _dailyReminderEnabled = value);
    await _box.put('dailyReminderEnabled', value);

    if (value) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: _dailyReminderTime.hour,
        minute: _dailyReminderTime.minute,
      );
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dailyReminderTime,
    );
    if (picked == null) return;

    setState(() => _dailyReminderTime = picked);
    await _box.put('dailyReminderHour', picked.hour);
    await _box.put('dailyReminderMinute', picked.minute);

    if (_dailyReminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: picked.hour,
        minute: picked.minute,
      );
    }
  }

  @override
  void dispose() {
    _serverController.dispose();
    super.dispose();
  }

  Future<bool> _confirm(BuildContext context) async {
    return (await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Are you sure?'),
            content: const Text(
              'This will delete entries stored locally on this device. This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        )) ??
        false;
  }

  Future<void> _clearLocalEntries() async {
    // Deleting only entry rows (int keys). Keep settings keys like 'serverUrl'.
    final keysToDelete = _box.keys.where((k) => k is int).toList();
    await _box.deleteAll(keysToDelete);
  }

  Future<void> _saveServerUrl() async {
    final url = _serverController.text.trim();

    // Basic validation
    if (url.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid server URL.')),
      );
      return;
    }

    await _box.put('serverUrl', url);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Server URL saved: $url')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: scheme.surface,
        foregroundColor: Colors.black87,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // -------------------------
          // AI / SERVER SETTINGS
          // -------------------------
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI Settings',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _serverController,
                    decoration: InputDecoration(
                      labelText: 'Server address',
                      hintText: 'http://10.0.2.2:8000',
                      prefixIcon: const Icon(Icons.link),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _saveServerUrl,
                          icon: const Icon(Icons.save),
                          label: const Text('Save'),
                          style: FilledButton.styleFrom(backgroundColor: teal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  //const Text(
                    //'On Android Emulator, using 10.0.2.2 to reach the computer’s localhost.',
                    //style: TextStyle(color: Colors.grey),
                  //),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // -------------------------
          // App Preferences
          // -------------------------
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Offline mode'),
                  subtitle: const Text('Disable AI companion and store data locally only.'),
                  value: _offlineOnly,
                  activeColor: teal,
                  onChanged: (v) async {
                    setState(() => _offlineOnly = v);
                    await _box.put('offlineOnly', v);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('Enable subtle vibration on actions.'),
                  value: _haptics,
                  activeColor: teal,
                  onChanged: (v) async {
                    setState(() => _haptics = v);
                    await _box.put('haptics', v);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // -------------------------
          // NOTIFICATIONS
          // -------------------------
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Daily reminder'),
                  subtitle: const Text('Get a daily notification to track your mood.'),
                  value: _dailyReminderEnabled,
                  activeColor: teal,
                  onChanged: _toggleDailyReminder,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Reminder time'),
                  subtitle: Text(_dailyReminderTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: _dailyReminderEnabled ? _pickReminderTime : null,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // -------------------------
          // Data
          // -------------------------
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Clear local data'),
                  subtitle: const Text('Deletes entries stored on this device.'),
                  trailing: Icon(Icons.delete_outline, color: Colors.red.shade400),
                  onTap: () async {
                    final ok = await _confirm(context);
                    if (!ok) return;

                    await _clearLocalEntries();

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Local entries cleared.')),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // -------------------------
          // SAFETY
          // -------------------------
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Icon(Icons.favorite_border, color: teal),
              title: const Text('Crisis resources'),
              subtitle: const Text('Open crisis support information.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                
                SafetyService.showCrisisIntervention(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
