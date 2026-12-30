import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/app_theme.dart';

/// Shared single-form page: icon, fields and one primary button.
class FormPage extends StatelessWidget {
  const FormPage({super.key, required this.title, required this.icon, required this.fields,
      required this.button, required this.onSubmit, this.loading = false});
  final String title, button;
  final IconData icon;
  final Map<TextEditingController, String> fields;
  final VoidCallback onSubmit;
  final bool loading;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppThemes.customAppBar(title: title, showBackButton: true),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Icon(icon, size: 88, color: Theme.of(context).colorScheme.primary).animate().scale(),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final f in fields.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextField(
                      controller: f.key,
                      obscureText: f.value.contains('Password'),
                      decoration: InputDecoration(labelText: f.value.tr),
                    ),
                  ),
                ElevatedButton(
                  onPressed: loading ? null : onSubmit,
                  child: loading ? const CircularProgressIndicator() : TrText(button),
                ),
              ]),
            ),
          ).animate().fadeIn().slideY(begin: .1),
        ]),
      );
}

class MenuTile extends StatelessWidget {
  const MenuTile(this.icon, this.title, this.onTap, {super.key, this.trailing});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: TrText(title),
          trailing: trailing ?? const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
