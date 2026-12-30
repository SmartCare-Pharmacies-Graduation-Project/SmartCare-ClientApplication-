import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/auth/presentation/Manager/request_bloc/request_bloc.dart';
import 'package:smartcare/features/auth/presentation/login/veiws/confirm_reset_code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  
  @override
  State<ForgotPasswordScreen> createState() => _State();
}

class _State extends State<ForgotPasswordScreen> {
  final input = TextEditingController();

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          if (state is AuthFailure) showErrorDialog(context, state.errorMessage);
          if (state is ResetCodeSentSuccess) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => ConfirmResetCodeScreen(email: input.text.trim())));
          }
        },
        builder: (context, state) => FormPage(
          title: 'Forgot Password',
          icon: Icons.lock_reset,
          fields: {input: 'Email'},
          button: 'Forgot Password',
          loading: state is AuthLoading,
          onSubmit: () {
            final value = input.text.trim();
            if (value.isNotEmpty) context.read<AuthBloc>().add(SendResetCodeEvent(value));
          },
        ),
      );
}
