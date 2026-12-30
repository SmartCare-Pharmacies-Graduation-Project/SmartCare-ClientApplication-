import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/auth/presentation/Manager/request_bloc/request_bloc.dart';

class ResetNewPasswordScreen extends StatefulWidget {
  const ResetNewPasswordScreen({super.key, required this.email});
  final String email;
  @override
  State<ResetNewPasswordScreen> createState() => _State();
}

class _State extends State<ResetNewPasswordScreen> {
  final input = TextEditingController();

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          if (state is AuthFailure) showErrorDialog(context, state.errorMessage);
          if (state is PasswordResetSuccess) {
            Navigator.of(context).popUntil((r) => r.isFirst);
          }
        },
        builder: (context, state) => FormPage(
          title: 'Reset Password',
          icon: Icons.password,
          fields: {input: 'New Password'},
          button: 'Reset Password',
          loading: state is AuthLoading,
          onSubmit: () {
            final value = input.text.trim();
            if (value.isNotEmpty) context.read<AuthBloc>().add(ResetPasswordEvent(widget.email, value));
          },
        ),
      );
}
