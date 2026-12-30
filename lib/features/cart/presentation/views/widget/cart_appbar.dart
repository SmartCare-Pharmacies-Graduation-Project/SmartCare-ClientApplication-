import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:flutter/material.dart';

class CartAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CartAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: Palette.surface,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Palette.ink),
        onPressed: () {},
      ),
      title: TrText(
        'Cart ',
        style: TextStyle(
          color: Palette.ink,
          fontWeight: FontWeight.w500,
          fontSize: 22,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
