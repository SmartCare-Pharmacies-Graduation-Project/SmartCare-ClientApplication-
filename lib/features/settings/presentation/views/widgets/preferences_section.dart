import 'package:smartcare/core/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:smartcare/features/settings/presentation/views/widgets/drodown_list.dart';
import 'package:smartcare/features/settings/presentation/views/widgets/settings_title.dart';
import 'package:smartcare/features/settings/presentation/views/widgets/setting_section.dart';

class PreferencesSection extends StatefulWidget {
  const PreferencesSection({super.key});

  @override
  State<PreferencesSection> createState() => _PreferencesSectionState();
}

class _PreferencesSectionState extends State<PreferencesSection> {
  @override
  Widget build(BuildContext context) {
    String? selectedLanguage = 'English';
    List<String> items = ['Arbic', 'English'];
    return settingsection(context, 'Preferences', [
      settingTile(
        icon: Icons.notifications,
        title: 'Notifications',
        subtitle: 'Enable app notifications',
        trailing: Switch(value: false, onChanged: (value) {}),
      ),
      settingTile(
        icon: Icons.dark_mode,
        title: 'Dark Mode',
        subtitle: 'Use dark theme throughout the app',
        trailing: ListenableBuilder(
          listenable: AppSettings.instance,
          builder: (context, _) => Switch(
            value: Theme.of(context).brightness == Brightness.dark,
            onChanged: (_) => AppSettings.instance.toggleTheme(Theme.of(context).brightness),
          ),
        ),
      ),
      settingTile(
        icon: Icons.language,
        title: 'Language',
        subtitle: 'Select your preferred language',
        trailing: TextButton(
          onPressed: AppSettings.instance.toggleLanguage,
          child: const Text('English / العربية'),
        ),
      ),
    ]);
  }
}
