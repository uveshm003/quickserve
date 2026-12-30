import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../services/auth_service.dart';
import '../widgets/panel.dart';
import '../widgets/quickserve_logo.dart';

const _steps = <(String, String)>[
  ('Pick the job', 'Cleaning, repairs, salon at home and more, with the price up front.'),
  ('Choose a time', 'Any day in the next month. Someone rated by people near you comes over.'),
  ('Pay your way', 'Online when you book, or in cash when the work is done.'),
];

/// First run: what the app does, on one page.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Future<void> _finish() async {
    try {
      await AuthService.markOnboardingSeen();
    } catch (_) {
      // Best-effort — a storage write failure shouldn't strand the user on
      // onboarding; worst case they see it again next launch.
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: Panel(
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _finish, child: const Text('Get started')),
          ),
        ),
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Panel(
                color: AppColors.petrol,
                padding: EdgeInsets.fromLTRB(AppSpacing.lg, MediaQuery.paddingOf(context).top + AppSpacing.xl, AppSpacing.lg, AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const QuickServeWordmark(markSize: 32),
                    const SizedBox(height: 88),
                    Text('Get the job\ndone at home', style: AppText.display.copyWith(color: AppColors.surface)),
                  ],
                ),
              ),
              Panel.rows(
                child: LinedRows(
                  children: [
                    for (final (title, body) in _steps)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppText.h2),
                            Text(body, style: AppText.body),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
