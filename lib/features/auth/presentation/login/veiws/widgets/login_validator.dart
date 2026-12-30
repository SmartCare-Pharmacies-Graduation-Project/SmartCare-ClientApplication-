import 'package:smartcare/core/app_strings.dart';
class LoginValidator {
  static String? validateFields({
    required String email,
    required String password,
  }) {
    if (email.trim().isEmpty) {
      return 'Please enter your email'.tr;
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      return 'Enter a valid email address'.tr;
    } else if (password.isEmpty) {
      return 'Please enter your password'.tr;
    } else if (password.length < 6) {
      return 'Password must be at least 6 characters'.tr;
    }

    return null;
  }
}
