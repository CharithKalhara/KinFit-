import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_settings.dart';
import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../authentication/account_access.dart';
import '../exercises/exercise.dart';

class StartGate extends StatelessWidget {
  const StartGate({super.key});

  Widget _choice(
    BuildContext context, {
    required String illustration,
    required String title,
    required String description,
    required String track,
  }) => KinfitTap(
    onTap: () => context.go('/auth/register?track=$track'),
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: KinfitColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KinfitColors.line),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              illustration,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: KinfitColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          KinfitIcon(Icons.chevron_right_rounded, color: KinfitColors.primary),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountAccess,
    builder: (context, _) => KinfitScaffold(
      body: SafeArea(
        child: accountAccess.authReady
            ? ListView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                children: [
                  const Center(
                    child: KinfitLogoMark(size: 58, cornerRadius: 16),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'KinFit',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Your In-Room Movement Coach When Your Trainer Isn’t There.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: KinfitColors.muted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Choose your experience',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select a path to create your account.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: KinfitColors.muted),
                  ),
                  const SizedBox(height: 16),
                  _choice(
                    context,
                    illustration: 'assets/onboarding/general-fitness-woman.png',
                    title: 'General fitness',
                    description: 'Everyday workouts and movement tracking.',
                    track: 'general',
                  ),
                  const SizedBox(height: 12),
                  _choice(
                    context,
                    illustration:
                        'assets/onboarding/arthritis-support-woman.png',
                    title: 'NCD / arthritis support',
                    description:
                        'Apply for gentle exercises. Access opens after an administrator reviews your documents.',
                    track: 'ncd',
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: KinfitTextButton(
                      onPressed: () => context.go('/auth/login'),
                      label: 'Already have an account? Sign in',
                    ),
                  ),
                ],
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KinfitLogoMark(size: 58, cornerRadius: 14),
                    const SizedBox(height: 20),
                    Theme.of(context).platform == TargetPlatform.iOS
                        ? CupertinoActivityIndicator(color: KinfitColors.primary)
                        : const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: KinfitColors.primary,
                          ),
                  ],
                ),
              ),
      ),
    ),
  );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;
  static const _items = [
    (
      Icons.accessibility_new_rounded,
      'Move with a little more confidence.',
      'KinFit helps you follow movement, count repetitions, and build a steady routine.',
    ),
    (
      Icons.center_focus_strong_rounded,
      'Your camera helps guide your form.',
      'On-device pose estimation looks for visible body landmarks while you exercise.',
    ),
    (
      Icons.shield_outlined,
      'Your privacy comes first.',
      'Camera frames and pose landmarks stay on your device. MediaPipe sends Google task, app/device version, and performance metrics; no frames or pose data are sent. KinFit is not medical advice.',
    ),
  ];
  static const _illustrations = [
    'assets/onboarding/movement.png',
    'assets/onboarding/pose-coaching.png',
    'assets/onboarding/privacy.png',
  ];
  bool get _isIOS => Theme.of(context).platform == TargetPlatform.iOS;
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _items.length - 1) {
      _chooseMode();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _chooseMode() async {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final mode = isIOS
        ? await showCupertinoModalPopup<UserMode>(
            context: context,
            builder: (context) => CupertinoPopupSurface(
              child: Container(
                color: KinfitColors.canvas,
                child: const _ModePicker(),
              ),
            ),
          )
        : await showModalBottomSheet<UserMode>(
            context: context,
            isScrollControlled: true,
            backgroundColor: KinfitColors.canvas,
            builder: (context) => const _ModePicker(),
          );
    if (mode == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('kinfit.mode', mode.name);
    if (mode == UserMode.supportive) await appSettings.setLargeText(true);
    await appSettings.completeOnboarding();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) => KinfitScaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
        child: Column(
          children: [
            Row(
              children: [
                const KinfitLogoMark(size: 26, cornerRadius: 7),
                const SizedBox(width: 7),
                const Text(
                  'KinFit',
                  style: TextStyle(
                    color: KinfitColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                  ),
                ),
                const Spacer(),
                if (_isIOS)
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    onPressed: _chooseMode,
                    child: const Text('Skip'),
                  )
                else
                  KinfitTextButton(onPressed: _chooseMode, label: 'Skip'),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _items.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 232,
                        height: 232,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              KinfitColors.softSurface,
                              KinfitColors.surface,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(_isIOS ? 36 : 60),
                          border: Border.all(color: KinfitColors.line),
                          boxShadow: [
                            BoxShadow(
                              color: KinfitColors.primary.withValues(alpha: .08),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          _illustrations[index],
                          width: 232,
                          height: 232,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'A BETTER WAY TO MOVE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: KinfitColors.primary,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: _isIOS ? 32 : null,
                              height: 1.12,
                            ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        item.$3,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: KinfitColors.muted,
                          height: 1.55,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _items.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: index == _page ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: index == _page
                        ? KinfitColors.primary
                        : KinfitColors.line,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_isIOS)
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  onPressed: _next,
                  child: Text(
                    _page == _items.length - 1
                        ? 'Choose your experience'
                        : 'Continue',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              )
            else
              PrimaryButton(
                label: _page == _items.length - 1
                    ? 'Choose your experience'
                    : 'Continue',
                onPressed: _next,
              ),
          ],
        ),
      ),
    ),
  );
}

class _ModePicker extends StatefulWidget {
  const _ModePicker();
  @override
  State<_ModePicker> createState() => _ModePickerState();
}

class _ModePickerState extends State<_ModePicker> {
  UserMode _mode = UserMode.general;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose your experience',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'You can change this later in the app.',
            style: TextStyle(color: KinfitColors.muted),
          ),
          const SizedBox(height: 18),
          _option(
            UserMode.general,
            Icons.bolt_rounded,
            'General fitness',
            'For everyday workouts and form awareness.',
          ),
          const SizedBox(height: 10),
          _option(
            UserMode.supportive,
            Icons.favorite_outline_rounded,
            'Supported movement',
            'A simpler, larger-text experience for older adults and people who prefer extra support.',
          ),
          const SizedBox(height: 17),
          PrimaryButton(
            label: 'Continue',
            onPressed: () => Navigator.pop(context, _mode),
          ),
        ],
      ),
    ),
  );
  Widget _option(
    UserMode mode,
    IconData icon,
    String title,
    String description,
  ) => KinfitTap(
    onTap: () => setState(() => _mode = mode),
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: KinfitColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: _mode == mode ? KinfitColors.primary : KinfitColors.line,
          width: _mode == mode ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          KinfitIcon(icon, color: KinfitColors.primary, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: KinfitColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: KinfitColors.muted,
                    height: 1.35,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          KinfitIcon(
            _mode == mode
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: KinfitColors.primary,
          ),
        ],
      ),
    ),
  );
}
