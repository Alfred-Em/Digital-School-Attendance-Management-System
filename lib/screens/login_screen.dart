// Presentation layer: validates a lightweight demo login and lets the user choose a role.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/user_role.dart';

/// A role selection and demo sign-in form; credentials are not sent to a server.
class LoginScreen extends StatefulWidget {
  /// Creates the login screen with a callback to lift the chosen role upward.
  const LoginScreen({required this.onLogin, super.key});

  /// Called after the form is valid so the app root can open the selected workspace.
  final ValueChanged<UserRole> onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Owns login form state and disposes its text controllers.
class _LoginScreenState extends State<LoginScreen> {
  /// Validates the demo form before navigation.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  /// Controller for the teacher or administrator name.
  final TextEditingController _nameController = TextEditingController();

  /// Controller for the demo password field.
  final TextEditingController _passwordController = TextEditingController();

  /// Selected role determines which tabs the root app presents.
  UserRole _selectedRole = UserRole.teacher;

  /// Releases both controllers so they do not outlive this login screen.
  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Builds an approachable role switch and a validated demo login form.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(
                        Icons.fact_check,
                        size: 36,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'School attendance,\nmade simple.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Group 7 · Digital School Attendance Management System',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    SegmentedButton<UserRole>(
                      segments: const <ButtonSegment<UserRole>>[
                        ButtonSegment(
                          value: UserRole.teacher,
                          icon: Icon(Icons.school_outlined),
                          label: Text('Teacher'),
                        ),
                        ButtonSegment(
                          value: UserRole.admin,
                          icon: Icon(Icons.admin_panel_settings_outlined),
                          label: Text('Admin'),
                        ),
                      ],
                      selected: <UserRole>{_selectedRole},
                      onSelectionChanged: (selection) {
                        setState(() => _selectedRole = selection.first);
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'e.g. Amina Mwakalinga',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Please enter your name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Demo password',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.length < 4
                          ? 'Enter at least 4 characters'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text('Continue as ${_selectedRole.label}'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Demo mode: enter any name and a password of 4+ characters.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Validates the form and sends the selected role to the app root.
  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onLogin(_selectedRole);
    }
  }
}
