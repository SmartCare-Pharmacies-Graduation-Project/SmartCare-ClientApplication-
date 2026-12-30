import 'package:smartcare/features/profile/presentation/Cubits/editprofile/editprofilestate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:smartcare/core/widget/error_view.dart';
import 'package:smartcare/features/profile/presentation/Cubits/profile/profilestate.dart';
import 'package:smartcare/features/profile/presentation/Cubits/editprofile/editprofilecubit.dart';
import 'package:smartcare/features/profile/presentation/Cubits/profile/profilecubit.dart';

class EditProfileBody extends StatelessWidget {
  const EditProfileBody({super.key});

  Widget _field(TextEditingController c, String label, IconData icon,
          {TextInputType? type, VoidCallback? onTap}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          keyboardType: type,
          readOnly: onTap != null,
          onTap: onTap,
          decoration: InputDecoration(labelText: label.tr, prefixIcon: Icon(icon)),
        ),
      );

  Widget _choice(String label, Map<int, String> options, int value, ValueChanged<int> set) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          TrText(label),
          for (final o in options.entries)
            ChoiceChip(label: TrText(o.value), selected: value == o.key, onSelected: (_) => set(o.key)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<Profilecubit>().state;
    return BlocConsumer<Editprofilecubit, EditProfilestate>(
      listener: (context, state) {
        final name = '${state.runtimeType}';
        if (name.contains('Failure')) {
          showErrorDialog(context, (state as dynamic).errMessage);
        } else if (name.contains('Success')) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: TrText('Profile saved successfully!')));
        }
      },
      builder: (context, state) {
        final cubit = context.read<Editprofilecubit>();
        if (profile is ProfileFailure) return ErrorView(profile.errMessage);
        if (profile is ProfileSuccess && !cubit.isInitialized) cubit.initializeFromProfile(profile);
        if (!cubit.isInitialized) return const Center(child: CircularProgressIndicator());
        final String? url = profile is ProfileSuccess ? (profile.model as dynamic).profileImageUrl : null;
        final ImageProvider? photo = cubit.profileImage != null
            ? FileImage(cubit.profileImage!)
            : (url != null && url.isNotEmpty ? NetworkImage(url) : null);
        return Form(
          key: cubit.formKey,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Center(
              child: GestureDetector(
                onTap: cubit.pickImage,
                child: Stack(alignment: AlignmentDirectional.bottomEnd, children: [
                  CircleAvatar(
                    radius: 58,
                    backgroundImage: photo,
                    child: photo == null ? const Icon(Icons.person, size: 60) : null,
                  ),
                  const CircleAvatar(radius: 18, child: Icon(Icons.camera_alt, size: 18)),
                ]),
              ),
            ).animate().scale(),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _field(cubit.firstNameController, 'First Name', Icons.person_outline),
                  _field(cubit.lastNameController, 'Last Name', Icons.person_outline),
                  _field(cubit.usernameController, 'Username', Icons.alternate_email),
                  _field(cubit.phoneController, 'Phone Number', Icons.phone_outlined, type: TextInputType.phone),
                  _field(cubit.dobController, 'Date of Birth', Icons.cake_outlined, onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.tryParse(cubit.dobController.text) ?? DateTime(2000),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) cubit.dobController.text = date.toIso8601String().split('T').first;
                  }),
                  _choice('Gender', {1: 'Male', 2: 'Female'}, cubit.gender, cubit.setGender),
                  _choice('Account Type', {0: 'Self Use', 1: 'Family Use'}, cubit.accountType, cubit.setAccountType),
                ]),
              ),
            ).animate().fadeIn().slideY(begin: .1),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => cubit.onSave(context), child: const TrText('Save Changes')),
            TextButton(onPressed: () => cubit.onCancel(context), child: const TrText('Cancel')),
          ]),
        );
      },
    );
  }
}
