import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/robot_config.dart';
import '../../providers/robot_provider.dart';
import '../../providers/settings_providers.dart';

/// Connection and developer settings.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _portController = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadConfig());
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    final config =
        await ref.read(robotConfigProvider.future).catchError((_) => RobotConfig.defaults());
    if (!mounted) return;
    setState(() {
      _ipController.text = config.ip;
      _portController.text = '${config.port}';
      _loaded = true;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveConfig() async {
    final ip = _ipController.text.trim();
    final port = int.tryParse(_portController.text.trim());
    if (ip.isEmpty) {
      _showSnack('Please enter the robot IP address.');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.robotIpPrefsKey, ip);
    await prefs.setInt(
      AppConstants.robotPortPrefsKey,
      port ?? AppConstants.defaultRobotPort,
    );
    ref.invalidate(robotConfigProvider);
    await ref.read(robotProvider.notifier).reconnect();
    if (!mounted) return;
    _showSnack('Robot endpoint saved. Reconnecting...');
  }

  @override
  Widget build(BuildContext context) {
    final config =
        ref.watch(robotConfigProvider).valueOrNull ?? RobotConfig.defaults();
    final mockMode = ref.watch(mockModeProvider);
    final firebaseConfigured = ref.watch(firebaseConfiguredProvider);
    final robot = ref.watch(robotProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Robot Connection',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ipController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Robot IP / Hostname',
              border: OutlineInputBorder(),
              hintText: '192.168.1.100',
              prefixIcon: Icon(Icons.router),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _portController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Port',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.numbers),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loaded ? _saveConfig : null,
            icon: const Icon(Icons.save),
            label: const Text('Save and Reconnect'),
          ),
          const SizedBox(height: 8),
          Text(
            'Current endpoint: ${config.baseUrl}',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => ref.read(robotProvider.notifier).reconnect(),
            icon: const Icon(Icons.refresh),
            label: const Text('Reconnect now'),
          ),
          const SizedBox(height: 24),

          Text(
            'Developer',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: mockMode,
            onChanged: (value) {
              ref.read(mockModeProvider.notifier).set(value);
              ref.read(robotProvider.notifier).reconnect();
            },
            title: const Text('Mock robot mode'),
            subtitle: const Text(
                'Simulates the robot locally instead of using the Raspberry Pi.'),
            secondary: const Icon(Icons.science_outlined),
          ),
          SwitchListTile(
            value: firebaseConfigured,
            onChanged: (value) {
              ref.read(firebaseConfiguredProvider.notifier).set(value);
            },
            title: const Text('Firebase Cloud Messaging'),
            subtitle: const Text(
                'Enable only after adding Firebase config files for this app. '
                'Push notifications for baby-cry events arrive via FCM.'),
            secondary: const Icon(Icons.notifications_active_outlined),
          ),
          const SizedBox(height: 24),

          Text(
            'Connection',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ListTile(
            dense: true,
            leading: Icon(
              robot.isConnected ? Icons.check_circle : Icons.circle,
              color: robot.isConnected ? AppTheme.success : AppTheme.danger,
            ),
            title: Text(robot.isConnected ? 'Connected' : 'Disconnected'),
          ),
          const SizedBox(height: 24),

          const Divider(),
          const SizedBox(height: 8),
          Text(
            'About',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppConstants.appName}\n${AppConstants.appTagline}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.disclaimer,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
