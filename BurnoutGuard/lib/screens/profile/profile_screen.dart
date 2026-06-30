// lib/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/error_snackbar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final stats = context.watch<StatsProvider>();
    final student = auth.student;

    if (student == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar + name ──────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  // Initials avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: Center(
                      child: Text(
                        student.initials,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    student.name,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    student.email,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),

                  // Info chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (student.university != null)
                        _InfoChip(
                            icon: Icons.school_outlined,
                            label: student.university!),
                      if (student.semester != null)
                        _InfoChip(
                            icon: Icons.tag_rounded,
                            label: 'Semester ${student.semester}'),
                      if (student.major != null)
                        _InfoChip(
                            icon: Icons.auto_stories_outlined,
                            label: student.major!),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Edit button
                  OutlinedButton.icon(
                    onPressed: () =>
                        _showEditBottomSheet(context, auth),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Stats summary ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Stats',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatTile(
                        label: 'Total\nCheck-ins',
                        value: stats.checkins.length.toString(),
                        color: AppTheme.primary,
                      ),
                      _StatTile(
                        label: 'Avg\nScore',
                        value: stats.checkins.isEmpty
                            ? '—'
                            : stats.averageScore.toStringAsFixed(1),
                        color: AppTheme.secondary,
                      ),
                      _StatTile(
                        label: 'Common\nLevel',
                        value: stats.mostCommonLevel,
                        color: AppTheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Logout ─────────────────────────────────────────────────────
            CustomButton(
              text: 'Log Out',
              onPressed: () => _confirmLogout(context, auth),
              outlined: true,
              color: const Color(0xFFF44336),
            ),
            const SizedBox(height: 20),

            // Version
            Text(
              '${AppConfig.appName} v${AppConfig.version}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
        title: const Text(
          'Log Out?',
          style: TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'You will be returned to the sign-in screen.',
          style: TextStyle(fontFamily: 'Poppins', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: 'Poppins', color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (_) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Log Out',
                style: TextStyle(
                    fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditBottomSheet(BuildContext context, AuthProvider auth) {
    final student = auth.student!;
    final nameCtrl = TextEditingController(text: student.name);
    final uniCtrl = TextEditingController(text: student.university ?? '');
    final semCtrl =
        TextEditingController(text: student.semester?.toString() ?? '');
    final majorCtrl = TextEditingController(text: student.major ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.inputBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Edit Profile',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Full Name',
                controller: nameCtrl,
                validator: Validators.name,
                prefixIcon: const Icon(Icons.person_outline, size: 20),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'University',
                controller: uniCtrl,
                prefixIcon: const Icon(Icons.school_outlined, size: 20),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Semester',
                controller: semCtrl,
                keyboardType: TextInputType.number,
                validator: Validators.semester,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                prefixIcon: const Icon(Icons.tag_rounded, size: 20),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Major',
                controller: majorCtrl,
                prefixIcon:
                    const Icon(Icons.auto_stories_outlined, size: 20),
              ),
              const SizedBox(height: 20),
              Consumer<AuthProvider>(
                builder: (ctx, authP, _) => CustomButton(
                  text: 'Save Changes',
                  isLoading: authP.isLoading,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final ok = await authP.updateProfile({
                      'name': nameCtrl.text.trim(),
                      if (uniCtrl.text.isNotEmpty)
                        'university': uniCtrl.text.trim(),
                      if (semCtrl.text.isNotEmpty)
                        'semester': int.tryParse(semCtrl.text),
                      if (majorCtrl.text.isNotEmpty)
                        'major': majorCtrl.text.trim(),
                    });
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (ok) {
                      AppSnackbar.showSuccess(ctx, 'Profile updated!');
                    } else {
                      AppSnackbar.showError(
                          ctx, authP.error ?? 'Update failed');
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.inputBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
