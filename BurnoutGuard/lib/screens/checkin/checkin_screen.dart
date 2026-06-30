// lib/screens/checkin/checkin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/checkin_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/checkin/progress_indicator.dart';
import '../../widgets/checkin/slider_question.dart';
import '../../widgets/checkin/toggle_question.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/error_snackbar.dart';
import '../../widgets/common/loading_overlay.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _pageController = PageController();

  static const _stepMeta = [
    {
      'title': 'Mental Health',
      'subtitle': 'Answer honestly — this is private',
      'icon': Icons.psychology_rounded,
    },
    {
      'title': 'Physical Health',
      'subtitle': 'Physical health affects stress significantly',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'Academic Factors',
      'subtitle': "Be honest about your study situation",
      'icon': Icons.school_rounded,
    },
    {
      'title': 'Social & Environment',
      'subtitle': 'Social factors deeply affect wellbeing',
      'icon': Icons.people_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Reset form when this screen is opened fresh
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CheckInProvider>().resetForm();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next(CheckInProvider provider) {
    if (provider.currentStep < 3) {
      provider.nextStep();
      _pageController.animateToPage(
        provider.currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _submit(provider);
    }
  }

  void _back(CheckInProvider provider) {
    if (provider.currentStep > 0) {
      provider.previousStep();
      _pageController.animateToPage(
        provider.currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submit(CheckInProvider provider) async {
    final ok = await provider.submitCheckin();
    if (!mounted) return;
    if (ok && provider.prediction != null) {
      Navigator.pushReplacementNamed(
        context,
        '/result',
        arguments: provider.prediction,
      );
    } else {
      AppSnackbar.showError(
          context, provider.error ?? 'Submission failed. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CheckInProvider>();
    final step = provider.currentStep;
    final data = provider.formData;

    return LoadingOverlay(
      isLoading: provider.isLoading,
      message: 'Analyzing your responses…',
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: Text(_stepMeta[step]['title'] as String),
          leading: step > 0
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  onPressed: () => _back(provider),
                )
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  onPressed: () => Navigator.pop(context),
                ),
        ),
        body: Column(
          children: [
            // ── Progress ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: CheckInProgressBar(currentStep: step, totalSteps: 4),
            ),

            // ── Step header ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _stepMeta[step]['icon'] as IconData,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How are you feeling?',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          _stepMeta[step]['subtitle'] as String,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ── Pages ──────────────────────────────────────────────────────
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _Step1(data: data, provider: provider),
                  _Step2(data: data, provider: provider),
                  _Step3(data: data, provider: provider),
                  _Step4(data: data, provider: provider),
                ],
              ),
            ),

            // ── Bottom navigation ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (step > 0) ...[
                    CustomButton(
                      text: 'Back',
                      onPressed: () => _back(provider),
                      outlined: true,
                      width: 100,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: CustomButton(
                      text: step == 3 ? 'Submit' : 'Next',
                      onPressed: () => _next(provider),
                      isLoading: provider.isLoading,
                      icon: step == 3
                          ? const Icon(Icons.send_rounded,
                              color: Colors.white, size: 18)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 1 — Mental Health ────────────────────────────────────────────────────
class _Step1 extends StatelessWidget {
  final Map<String, dynamic> data;
  final CheckInProvider provider;
  const _Step1({required this.data, required this.provider});

  @override
  Widget build(BuildContext context) {
    return _StepScrollView(children: [
      SliderQuestion(
        label: 'How anxious do you feel?',
        min: 0,
        max: 21,
        divisions: 21,
        leftLabel: 'Calm',
        rightLabel: 'Very Anxious',
        value: (data['anxiety_level'] as num).toDouble(),
        onChanged: (v) => provider.updateField('anxiety_level', v),
      ),
      SliderQuestion(
        label: 'How is your self-confidence?',
        min: 0,
        max: 30,
        divisions: 30,
        leftLabel: 'Very Low',
        rightLabel: 'Very High',
        value: (data['self_esteem'] as num).toDouble(),
        onChanged: (v) => provider.updateField('self_esteem', v),
        reverseColor: true,
      ),
      ToggleQuestion(
        label: 'Do you have a history of mental health issues?',
        options: const ['No', 'Yes'],
        selectedIndex: (data['mental_health_history'] as num).toInt(),
        onChanged: (i) => provider.updateField('mental_health_history', i),
      ),
      SliderQuestion(
        label: 'How depressed do you feel?',
        min: 0,
        max: 27,
        divisions: 27,
        leftLabel: 'None',
        rightLabel: 'Severe',
        value: (data['depression'] as num).toDouble(),
        onChanged: (v) => provider.updateField('depression', v),
      ),
      SliderQuestion(
        label: 'Headache frequency this week?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Never',
        rightLabel: 'Daily',
        value: (data['headache'] as num).toDouble(),
        onChanged: (v) => provider.updateField('headache', v),
      ),
    ]);
  }
}

// ── Step 2 — Physical Health ──────────────────────────────────────────────────
class _Step2 extends StatelessWidget {
  final Map<String, dynamic> data;
  final CheckInProvider provider;
  const _Step2({required this.data, required this.provider});

  @override
  Widget build(BuildContext context) {
    return _StepScrollView(children: [
      SliderQuestion(
        label: 'How is your blood pressure?',
        min: 1,
        max: 3,
        divisions: 2,
        leftLabel: 'Normal',
        rightLabel: 'High',
        value: (data['blood_pressure'] as num).toDouble(),
        onChanged: (v) => provider.updateField('blood_pressure', v),
      ),
      SliderQuestion(
        label: 'How well did you sleep?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Terrible',
        rightLabel: 'Excellent',
        value: (data['sleep_quality'] as num).toDouble(),
        onChanged: (v) => provider.updateField('sleep_quality', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'Any breathing difficulties?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'None',
        rightLabel: 'Severe',
        value: (data['breathing_problem'] as num).toDouble(),
        onChanged: (v) => provider.updateField('breathing_problem', v),
      ),
      SliderQuestion(
        label: 'Noise level in your environment?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Quiet',
        rightLabel: 'Very Noisy',
        value: (data['noise_level'] as num).toDouble(),
        onChanged: (v) => provider.updateField('noise_level', v),
      ),
      SliderQuestion(
        label: 'Rate your living conditions',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Very Poor',
        rightLabel: 'Excellent',
        value: (data['living_conditions'] as num).toDouble(),
        onChanged: (v) => provider.updateField('living_conditions', v),
        reverseColor: true,
      ),
    ]);
  }
}

// ── Step 3 — Academic Factors ─────────────────────────────────────────────────
class _Step3 extends StatelessWidget {
  final Map<String, dynamic> data;
  final CheckInProvider provider;
  const _Step3({required this.data, required this.provider});

  @override
  Widget build(BuildContext context) {
    return _StepScrollView(children: [
      SliderQuestion(
        label: 'Do you feel safe in your environment?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Unsafe',
        rightLabel: 'Very Safe',
        value: (data['safety'] as num).toDouble(),
        onChanged: (v) => provider.updateField('safety', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'Are your basic needs (food, water) met?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Not Met',
        rightLabel: 'Fully Met',
        value: (data['basic_needs'] as num).toDouble(),
        onChanged: (v) => provider.updateField('basic_needs', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'How is your academic performance?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Struggling',
        rightLabel: 'Excellent',
        value: (data['academic_performance'] as num).toDouble(),
        onChanged: (v) => provider.updateField('academic_performance', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'How heavy is your study load?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Light',
        rightLabel: 'Overwhelming',
        value: (data['study_load'] as num).toDouble(),
        onChanged: (v) => provider.updateField('study_load', v),
      ),
      SliderQuestion(
        label: 'Relationship with your teachers?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Very Poor',
        rightLabel: 'Excellent',
        value: (data['teacher_student_relationship'] as num).toDouble(),
        onChanged: (v) =>
            provider.updateField('teacher_student_relationship', v),
        reverseColor: true,
      ),
    ]);
  }
}

// ── Step 4 — Social & Environment ────────────────────────────────────────────
class _Step4 extends StatelessWidget {
  final Map<String, dynamic> data;
  final CheckInProvider provider;
  const _Step4({required this.data, required this.provider});

  @override
  Widget build(BuildContext context) {
    return _StepScrollView(children: [
      SliderQuestion(
        label: 'How worried are you about your career?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Not Worried',
        rightLabel: 'Extremely',
        value: (data['future_career_concerns'] as num).toDouble(),
        onChanged: (v) =>
            provider.updateField('future_career_concerns', v),
      ),
      SliderQuestion(
        label: 'How much social support do you have?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'None',
        rightLabel: 'Very Strong',
        value: (data['social_support'] as num).toDouble(),
        onChanged: (v) => provider.updateField('social_support', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'How much peer pressure do you face?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'None',
        rightLabel: 'Extreme',
        value: (data['peer_pressure'] as num).toDouble(),
        onChanged: (v) => provider.updateField('peer_pressure', v),
      ),
      SliderQuestion(
        label: 'Involvement in extracurricular activities?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'None',
        rightLabel: 'Very Active',
        value: (data['extracurricular_activities'] as num).toDouble(),
        onChanged: (v) =>
            provider.updateField('extracurricular_activities', v),
        reverseColor: true,
      ),
      SliderQuestion(
        label: 'Have you experienced bullying?',
        min: 0,
        max: 5,
        divisions: 5,
        leftLabel: 'Never',
        rightLabel: 'Frequently',
        value: (data['bullying'] as num).toDouble(),
        onChanged: (v) => provider.updateField('bullying', v),
      ),
    ]);
  }
}

/// Shared scrollable container for each step's questions.
class _StepScrollView extends StatelessWidget {
  final List<Widget> children;
  const _StepScrollView({required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: children
            .map((w) => Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusCard),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: w,
                  ),
                ))
            .toList(),
      ),
    );
  }
}