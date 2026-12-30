import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/app_theme.dart';

/// Small semi-transparent navigation bar with Home in the middle.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.favorite_border, 'Favourite'),
    (Icons.home_rounded, 'Home'),
    (Icons.storefront_outlined, 'Stores'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: ColoredBox(
              color: Palette.surface.withValues(alpha: .75),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                for (var i = 0; i < _items.length; i++)
                  AnimatedScale(
                    scale: i == index ? 1.15 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: IconButton(
                      tooltip: _items[i].$2.tr,
                      isSelected: i == index,
                      style: IconButton.styleFrom(
                          backgroundColor: i == index ? primary.withValues(alpha: .18) : null),
                      icon: Icon(_items[i].$1, color: i == index ? primary : Palette.ink),
                      onPressed: () => onTap(i),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
