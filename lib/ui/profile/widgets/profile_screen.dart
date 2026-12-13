import 'package:material_ui/material_ui.dart';

import '../../core/reusable_components/app_text_field.dart';
import '../../core/reusable_components/continue_btn.dart';
import '../../core/themes/app_colors.dart';
import '../profile_view_model.dart';

const _cisyLogo = "assets/images/app_logo.png";
const _passwordPlaceholder = "••••••••";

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
  final _passwordController = TextEditingController(text: _passwordPlaceholder);
  final _dateOfBirthController = TextEditingController();
  final _countryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_syncControllers);
    _syncControllers();
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncControllers);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dateOfBirthController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  // Fill the fields with the saved profile, but never overwrite user input.
  void _syncControllers() {
    final profile = widget.viewModel.profile;
    if (profile == null || widget.viewModel.isEditing) return;

    _nameController.text = profile.name;
    _emailController.text = profile.email;
    _dateOfBirthController.text = _formatDate(profile.dateOfBirth);
    _countryController.text = profile.country;
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");
    return "$day/$month/${date.year}";
  }

  Future<void> _save() async {
    final profile = widget.viewModel.profile;
    if (profile == null || !_formKey.currentState!.validate()) return;

    await widget.viewModel.save(
      profile.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      ),
    );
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
              ? const Center(child: CircularProgressIndicator())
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
                          child: Image.asset(_cisyLogo),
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
                        readOnly: !isEditing,
                        keyboardType: TextInputType.emailAddress,
                        validator: ProfileViewModel.validateEmail,
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: "Password",
                        controller: _passwordController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: "Date of Birth",
                        controller: _dateOfBirthController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: "Country/Region",
                        controller: _countryController,
                        readOnly: true,
                      ),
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
