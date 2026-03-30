import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

import '../viewmodel/settingsVewModel.dart';
import '../service/notification_service.dart';
import 'mytheme.dart';

class Settings extends StatefulWidget {
  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SettingsList(
          darkTheme: SettingsThemeData(
            settingsListBackground: MyTheme.dark().scaffoldBackgroundColor,
            settingsSectionBackground: MyTheme.dark().scaffoldBackgroundColor,
          ),
          lightTheme: SettingsThemeData(
            settingsListBackground: MyTheme.light().scaffoldBackgroundColor,
            settingsSectionBackground: MyTheme.light().scaffoldBackgroundColor,
          ),
          sections: [
            SettingsSection(
              title: const Text('Theme'),
              tiles: [
                SettingsTile.switchTile(
                  initialValue: context.watch<SettingViewModel>().isDark,
                  onToggle: (bool value) {
                    context.read<SettingViewModel>().isDark = value;
                  },
                  title: const Text('Dark mode'),
                  leading: const Icon(Icons.invert_colors),
                ),
              ],
            ),
            SettingsSection(
              title: const Text('Notifications'),
              tiles: [
                SettingsTile.switchTile(
                  initialValue: context
                      .watch<SettingViewModel>()
                      .notificationsEnabled,
                  onToggle: (bool value) async {
                    final enabled = await context
                        .read<SettingViewModel>()
                        .setNotificationsEnabled(value);
                    if (!enabled && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Les notifications ne sont pas disponibles sur cet appareil.',
                          ),
                        ),
                      );
                    }
                  },
                  title: const Text('Flight Alerts'),
                  description: const Text(
                    'Get notified before your bookmarked flights depart',
                  ),
                  leading: const Icon(Icons.notifications),
                ),
                if (!context.watch<SettingViewModel>().notificationsAvailable)
                  SettingsTile(
                    title: Text('Notifications indisponibles'),
                    description: Text(
                      'Cet appareil ne prend pas en charge les notifications ou elles sont désactivées.',
                    ),
                    leading: Icon(Icons.notifications_off),
                  ),
                if (context.watch<SettingViewModel>().notificationsEnabled)
                  SettingsTile(
                    title: const Text('Notification Time'),
                    value: Text(
                      '${context.watch<SettingViewModel>().hoursBeforeNotification} hours before',
                    ),
                    leading: const Icon(Icons.timer),
                    onPressed: (BuildContext context) {
                      _showHoursSelectorDialog(context);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showHoursSelectorDialog(BuildContext context) {
    final currentHours = context
        .read<SettingViewModel>()
        .hoursBeforeNotification;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notify me before'),
        content: SizedBox(
          width: 300,
          child: ListView(
            shrinkWrap: true,
            children: [1, 3, 6, 12, 24, 48, 72]
                .map(
                  (hours) => RadioListTile<int>(
                    title: Text('$hours hours before departure'),
                    value: hours,
                    groupValue: currentHours,
                    onChanged: (value) async {
                      if (value != null) {
                        await context
                            .read<SettingViewModel>()
                            .setHoursBeforeNotification(value);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                      }
                    },
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final sent = await NotificationService().showTestNotification();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      sent
                          ? 'Notification de test envoyée !'
                          : 'Les notifications ne sont pas disponibles sur cet appareil.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Test'),
          ),
        ],
      ),
    );
  }
}
