import 'package:smartcare/features/profile/presentation/Cubits/profile/profilecubit.dart';
import 'package:smartcare/features/profile/presentation/Cubits/profile/profilestate.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:smartcare/core/app_theme.dart';
import 'package:smartcare/features/profile/presentation/views/edit_profile_screen.dart';
import 'package:smartcare/features/Orders/presentation/view/screen/orders_screen.dart';
import 'package:smartcare/features/profile/presentation/views/address_screen.dart';
import 'package:smartcare/features/profile/presentation/views/change_password_screen.dart';
import 'package:smartcare/features/settings/presentation/views/setting_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    return Scaffold(
      appBar: AppThemes.customAppBar(title: 'My Profile'),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), children: [
        BlocBuilder<Profilecubit, Profilestate>(builder: (context, state) {
          if (state is ProfileFailure) return ErrorView(state.errMessage);
          if (state is! ProfileSuccess) {
            if (state is! Profilloading) Future.microtask(context.read<Profilecubit>().fetchProfiledata);
            return const Center(child: CircularProgressIndicator());
          }
          final user = state.model.data;
          final url = user?.profileImageUrl ?? '';
          return Column(children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: url.isEmpty ? null : NetworkImage(url),
              child: url.isEmpty ? const Icon(Icons.person, size: 48) : null,
            ),
            const SizedBox(height: 8),
            Text('${user?.firstName ?? ''} ${user?.lastName ?? ''}', style: Theme.of(context).textTheme.titleLarge),
            Text(user?.email ?? ''),
            Text(user?.phoneNumber ?? ''),
          ]);
        }),
        const SizedBox(height: 16),
        MenuTile(Icons.edit_outlined, 'Edit Profile', () => open(const EditProfileScreen())),
        MenuTile(Icons.receipt_long_outlined, 'My orders', () => open(OrdersScreen())),
        MenuTile(Icons.location_on_outlined, 'My Addresses', () => open(const AddressScreen())),
        MenuTile(Icons.lock_outline, 'Change Password', () => open(const ChangePasswordScreen())),
        MenuTile(Icons.settings_outlined, 'Settings', () => open(const SettingScreen())),
      ]),
    );
  }
}
