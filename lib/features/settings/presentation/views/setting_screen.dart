import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:smartcare/core/app_settings.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/features/auth/presentation/Manager/auth_cubit/authcubit_cubit.dart';
import 'package:smartcare/features/auth/presentation/login/veiws/login_screen.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppThemes.customAppBar(title: 'Settings', showBackButton: true),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        MenuTile(Icons.dark_mode_outlined, 'Dark Mode', () => settings.toggleTheme(brightness),
            trailing: Switch(value: brightness == Brightness.dark, onChanged: (_) => settings.toggleTheme(brightness))),
        MenuTile(Icons.language, 'Language', settings.toggleLanguage, trailing: const Text('EN / ع')),
        MenuTile(Icons.logout, 'Logout', () async {
          final navigator = Navigator.of(context);
          await context.read<AuthCubit>().logout();
          navigator.pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
        }),
      ]),
    );
  }
}
