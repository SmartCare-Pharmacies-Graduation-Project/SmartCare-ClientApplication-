import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/ui.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/auth/presentation/Manager/request_bloc/request_bloc.dart';
import 'package:smartcare/features/auth/presentation/login/veiws/reset_new_password_screen.dart';

class ConfirmResetCodeScreen extends StatefulWidget {
  const ConfirmResetCodeScreen({super.key, required this.email});
  final String email;
  @override
  State<ConfirmResetCodeScreen> createState() => _State();
}

class _State extends State<ConfirmResetCodeScreen> {
  final input = TextEditingController();

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;
          if (state is AuthFailure) showErrorDialog(context, state.errorMessage);
          if (state is ResetCodeConfirmedSuccess) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => ResetNewPasswordScreen(email: widget.email)));
          }
        },
        builder: (context, state) => FormPage(
          title: 'Confirm Code',
          icon: Icons.mark_email_read,
          fields: {input: 'Code'},
          button: 'Confirm Code',
          loading: state is AuthLoading,
          onSubmit: () {
            final value = input.text.trim();
            if (value.isNotEmpty) context.read<AuthBloc>().add(ConfirmResetCodeEvent(widget.email, value));
          },
        ),
      );
}
