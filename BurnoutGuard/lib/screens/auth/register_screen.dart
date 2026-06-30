// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/error_snackbar.dart';
import '../../widgets/common/loading_overlay.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _universityCtrl = TextEditingController();
  final _semesterCtrl = TextEditingController();
  final _majorCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _universityCtrl.dispose();
    _semesterCtrl.dispose();
    _majorCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.register({
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'password': _passCtrl.text,
      if (_universityCtrl.text.isNotEmpty)
        'university': _universityCtrl.text.trim(),
      if (_semesterCtrl.text.isNotEmpty)
        'semester': int.tryParse(_semesterCtrl.text),
      if (_majorCtrl.text.isNotEmpty)
        'major': _majorCtrl.text.trim(),
    });

    if (!mounted) return;
    if (ok) {
      AppSnackbar.showSuccess(context, 'Account created! Welcome 🎉');
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } else {
      AppSnackbar.showError(context, auth.error ?? 'Registration failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return LoadingOverlay(
      isLoading: auth.isLoading,
      message: 'Creating account…',
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppTheme.textPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Create Account 🎓',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Join thousands of students tracking their wellbeing',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Required fields ────────────────────────────────────
                  _sectionLabel('Required'),
                  const SizedBox(height: 12),

                  CustomTextField(
                    label: 'Full Name',
                    hint: 'John Doe',
                    controller: _nameCtrl,
                    validator: Validators.name,
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Email',
                    hint: 'your@email.com',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    prefixIcon: const Icon(Icons.email_outlined, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Password',
                    hint: 'Min. 6 characters',
                    controller: _passCtrl,
                    obscureText: true,
                    showToggleObscure: true,
                    validator: Validators.password,
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Confirm Password',
                    hint: 'Re-enter password',
                    controller: _confirmPassCtrl,
                    obscureText: true,
                    showToggleObscure: true,
                    validator: (v) =>
                        Validators.confirmPassword(v, _passCtrl.text),
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 24),

                  // ── Optional fields ────────────────────────────────────
                  _sectionLabel('Optional'),
                  const SizedBox(height: 12),

                  CustomTextField(
                    label: 'University',
                    hint: 'e.g. University of XYZ',
                    controller: _universityCtrl,
                    prefixIcon: const Icon(Icons.school_outlined, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Semester',
                    hint: '1 – 12',
                    controller: _semesterCtrl,
                    keyboardType: TextInputType.number,
                    validator: Validators.semester,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Major / Field of Study',
                    hint: 'e.g. Computer Science',
                    controller: _majorCtrl,
                    prefixIcon: const Icon(Icons.auto_stories_outlined, size: 20),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _register(),
                  ),
                  const SizedBox(height: 28),

                  CustomButton(
                    text: 'Create Account',
                    onPressed: _register,
                    isLoading: auth.isLoading,
                  ),
                  const SizedBox(height: 20),

                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: 'Sign In',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
          letterSpacing: 1,
        ),
      );
}
