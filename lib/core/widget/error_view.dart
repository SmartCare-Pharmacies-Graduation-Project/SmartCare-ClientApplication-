import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smartcare/core/app_strings.dart';

/// Turns technical failures into a short message a customer understands.
String friendly(Object? error) {
  final text = '$error';
  final lower = text.toLowerCase();
  if (RegExp('socket|connection|timeout|network').hasMatch(lower)) {
    return 'Check your internet connection and try again.'.tr;
  }
  if (RegExp('server|500|502|503|exception').hasMatch(lower)) {
    return 'The server is busy. Please try again shortly.'.tr;
  }
  if (RegExp('401|unauthorized|token').hasMatch(lower)) {
    return 'Your session ended. Please log in again.'.tr;
  }
  return text.tr;
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key});
  final Object? error;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.cloud_off_rounded, size: 72, color: Theme.of(context).colorScheme.error)
                .animate()
                .scale(curve: Curves.elasticOut, duration: 700.ms)
                .then()
                .shake(),
            const SizedBox(height: 16),
            Text('Oops'.tr, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(friendly(error), textAlign: TextAlign.center),
          ]).animate().fadeIn().slideY(begin: .1),
        ),
      );
}

Future<void> showErrorDialog(BuildContext context, Object? error) => showDialog(
      context: context,
      builder: (dialog) => AlertDialog(
        content: SizedBox(height: 240, width: 280, child: ErrorView(error)),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(dialog), child: Text('Got it'.tr)),
        ],
      ).animate().scale(begin: const Offset(.85, .85), curve: Curves.easeOutBack).fadeIn(),
    );
