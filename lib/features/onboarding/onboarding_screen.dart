import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_settings.dart';
import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../exercises/exercise.dart';

class StartGate extends StatefulWidget {
  const StartGate({super.key});
  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    context.go(
      prefs.getBool('kinfit.onboarding.complete') == true
          ? '/home'
          : '/onboarding',
    );
  }

  @override
  Widget build(BuildContext context) => KinfitScaffold(
    backgroundColor: KinfitColors.green,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KinfitLogoMark(size: 58, cornerRadius: 14),
          const SizedBox(height: 12),
          const Text(
            'KinFit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 35,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 18,
            height: 18,
            child: Theme.of(context).platform == TargetPlatform.iOS
                ? CupertinoActivityIndicator(color: KinfitColors.lime)
                : const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: KinfitColors.lime,
                  ),
          ),
        ],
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
    await prefs.setBool('kinfit.onboarding.complete', true);
    await prefs.setString('kinfit.mode', mode.name);
    if (mode == UserMode.supportive) await appSettings.setLargeText(true);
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
                    color: KinfitColors.green,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                  ),
                ),
                const Spacer(),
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
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          color: KinfitColors.softSurface,
                          borderRadius: BorderRadius.circular(60),
                        ),
                        child: index == 0
                            ? const KinfitLogoMark(size: 96, cornerRadius: 20)
                            : KinfitIcon(
                                item.$1,
                                size: 94,
                                color: KinfitColors.green,
                              ),
                      ),
                      const SizedBox(height: 36),
                      Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 13),
                      Text(
                        item.$3,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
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
                        ? KinfitColors.green
                        : KinfitColors.line,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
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
          const Text(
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
          color: _mode == mode ? KinfitColors.green : KinfitColors.line,
          width: _mode == mode ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          KinfitIcon(icon, color: KinfitColors.green, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: KinfitColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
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
            color: KinfitColors.green,
          ),
        ],
      ),
    ),
  );
}
