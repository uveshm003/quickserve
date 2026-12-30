import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/auth_service.dart';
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
      backgroundColor: AppColors.yellow,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - AppSpacing.xxl * 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // The mark's yellow plate disappears into the page, so line up the Q itself with the text.
                        Transform.translate(offset: const Offset(-12, 0), child: const QuickServeLogo(size: 72)),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                          child: Text('Get the job\ndone at home', style: AppText.display.copyWith(fontSize: 44)),
                        ),
                        Column(
                          children: [
                            for (final (i, (title, body)) in _steps.indexed)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                                decoration: const BoxDecoration(
                                  border: Border(top: BorderSide(color: AppColors.ink, width: 1.5)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: AppSpacing.lg),
                                      child: Text('${i + 1}', style: AppText.figures(28)),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(title, style: AppText.h2),
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(body, style: AppText.body),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxl),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.surface),
                  onPressed: _finish,
                  child: const Text('Get started'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
