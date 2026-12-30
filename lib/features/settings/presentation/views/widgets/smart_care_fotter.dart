import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:flutter/material.dart';

class SmartCareFooter extends StatelessWidget {
  const SmartCareFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.0,
                height: 10.0,
                decoration: const BoxDecoration(
                  color: Colors.lightGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8.0),
              TrText(
                'SmartCare v1.0.0',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.normal,
                  color: Palette.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16.0),
        const TrText(
          '© 2025 SmartCare. All rights reserved.',
          style: TextStyle(fontSize: 14.0, color: Colors.grey),
        ),
      ],
    );
  }
}
