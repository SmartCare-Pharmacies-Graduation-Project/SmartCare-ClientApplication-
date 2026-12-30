import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:dio/dio.dart';
import 'package:smartcare/core/api/dio_consumer.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/profile/data/repo/profile_repoimplemtation.dart';
import 'package:smartcare/features/profile/presentation/Cubits/profile/profilecubit.dart';
import 'package:smartcare/features/profile/presentation/Cubits/profile/profilestate.dart';
import 'package:smartcare/features/profile/data/Model/input_model/change_password_request.dart';
import 'package:smartcare/features/auth/presentation/login/veiws/login_screen.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _State();
}

class _State extends State<ChangePasswordScreen> {
  final email = TextEditingController(), password = TextEditingController();

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => Profilecubit(ProfileRepoimplemtation(api: DioConsumer(Dio()))),
        child: BlocConsumer<Profilecubit, Profilestate>(
          listener: (context, state) {
            if (state is ProfileFailure) showErrorDialog(context, state.errMessage);
            if (state is ChangePasswordSuccess) {
              Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            }
          },
          builder: (context, state) => FormPage(
            title: 'Change Password',
            icon: Icons.shield_outlined,
            fields: {email: 'Email', password: 'New Password'},
            button: 'Change Password',
            onSubmit: () {
              if (email.text.isEmpty || password.text.isEmpty) return;
              context.read<Profilecubit>().ChangePassword(
                  ChangePasswordRequest(email: email.text.trim(), newpassword: password.text));
            },
          ),
        ),
      );
}
