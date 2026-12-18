import 'package:material_ui/material_ui.dart';

import '../../core/reusable_components/app_country_field.dart';
import '../../core/reusable_components/app_date_field.dart';
import '../../core/reusable_components/app_text_field.dart';
import '../../core/reusable_components/continue_btn.dart';
import '../../core/themes/app_colors.dart';
import '../profile_view_model.dart';
import 'package:go_router/go_router.dart';
import '../../../routing/routes.dart';

const _cisyLogo = "assets/images/app_logo.png";

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.viewModel});

  final ProfileViewModel viewModel;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _countryCode;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_syncControllers);
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncControllers);
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Fill the fields with the saved profile, but never overwrite user input.
  void _syncControllers() {
    final profile = widget.viewModel.profile;
    if (profile == null || widget.viewModel.isEditing) return;

    _nameController.text = profile.name;
    _emailController.text = profile.email;
    _dateOfBirth = profile.dateOfBirth;
    _countryCode = profile.country;
  }

  Future<void> _save() async {
    final profile = widget.viewModel.profile;
    if (profile == null || !_formKey.currentState!.validate()) return;

    await widget.viewModel.save(
      profile.copyWith(
        name: _nameController.text.trim(),
        dateOfBirth: _dateOfBirth,
        country: _countryCode,
      ),
    );
  }

  void _changePassword() {
    // TODO: start change password flow via Clerk
    context.push(Routes.changePassword);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log out"),
        content: const Text("Do you really want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text("Log out"),
          ),
        ],
      ),
    );

    if (confirmed == true) await widget.viewModel.logout();
  }

  void _cancel() {
    // Clear validation errors first, then restore the saved values
    _formKey.currentState?.reset();
    widget.viewModel.cancelEditing();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;
        final hasProfile = viewModel.profile != null;
        final isEditing = viewModel.isEditing;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              isEditing ? "Edit Profile" : "My Profile",
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              if (hasProfile && !isEditing)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: "Edit profile",
                  onPressed: viewModel.startEditing,
                ),
            ],
          ),
          body: !hasProfile
              ? Center(
                  child: viewModel.errorMessage == null
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(viewModel.errorMessage!),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: viewModel.load,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                              ),
                              child: const Text("Try again"),
                            ),
                          ],
                        ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 120,
                            height: 120,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary),
                            ),
                            child: Image.asset(_cisyLogo, fit: BoxFit.contain),
                          ),
                        ),
                        const SizedBox(height: 32),
                        AppTextField(
                          label: "Name",
                          controller: _nameController,
                          readOnly: !isEditing,
                          validator: ProfileViewModel.validateName,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          label: "Email",
                          controller: _emailController,
                          readOnly: true,
                          fillColor: isEditing ? Colors.grey.shade100 : null,
                          helperText:
                              isEditing ? "Email can't be changed" : null,
                          suffixIcon: isEditing
                              ? Icon(
                                  Icons.lock_outline,
                                  size: 20,
                                  color: Colors.grey.shade400,
                                )
                              : null,
                        ),
                        const SizedBox(height: 20),
                        AppDateField(
                          label: "Date of Birth",
                          value: _dateOfBirth,
                          onChanged: isEditing
                              ? (date) => setState(() => _dateOfBirth = date)
                              : null,
                        ),
                        const SizedBox(height: 20),
                        AppCountryField(
                          label: "Country/Region",
                          value: _countryCode,
                          enabled: isEditing,
                          onChanged: (code) =>
                              setState(() => _countryCode = code),
                          validator: (value) => value == null || value.isEmpty
                              ? "Select your country"
                              : null,
                        ),
                        if (!isEditing) ...[
                          const SizedBox(height: 32),
                          OutlinedButton.icon(
                            onPressed: _changePassword,
                            icon: const Icon(Icons.lock_outline),
                            label: const Text("Change password"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _confirmLogout,
                            icon: const Icon(Icons.logout),
                            label: const Text("Log out"),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ],
                        if (isEditing) ...[
                          const SizedBox(height: 32),
                          ContinueButton(
                            label: "Save",
                            isLoading: viewModel.isLoading,
                            onPressed: _save,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: viewModel.isLoading ? null : _cancel,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey.shade700,
                            ),
                            child: const Text("Cancel"),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}