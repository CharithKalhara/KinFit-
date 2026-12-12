import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_settings.dart';
import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../authentication/auth_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _signOut() async {
    await const AuthRepository().signOut();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    return AppPage(
      title: 'Profile & settings',
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: KinfitColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: KinfitColors.line),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: KinfitColors.softSurface,
                  child: KinfitIcon(
                    Icons.person_outline,
                    color: KinfitColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'Your Kinfit profile',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? 'Local device profile',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Preferences'),
          const SizedBox(height: 9),
          AnimatedBuilder(
            animation: appSettings,
            builder: (context, _) {
              final preferences = Column(
                children: [
                  _PreferenceToggle(
                    title: 'Voice guidance',
                    subtitle: 'Spoken cues during movement',
                    icon: Icons.volume_up_outlined,
                    value: appSettings.voiceFeedback,
                    onChanged: appSettings.setVoiceFeedback,
                  ),
                  const Divider(height: 1, indent: 54),
                  _PreferenceToggle(
                    title: 'Larger text',
                    subtitle: 'Use more readable text sizes',
                    icon: Icons.text_fields,
                    value: appSettings.largeText,
                    onChanged: appSettings.setLargeText,
                  ),
                  const Divider(height: 1, indent: 54),
                  _PreferenceToggle(
                    title: 'OLED dark mode',
                    subtitle: 'Use a true-black background',
                    icon: Icons.dark_mode_outlined,
                    value: appSettings.oledDarkMode,
                    onChanged: appSettings.setOledDarkMode,
                  ),
                ],
              );
              return Container(
                decoration: BoxDecoration(
                  color: KinfitColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: KinfitColors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: preferences,
              );
            },
          ),
          const SizedBox(height: 16),
          const SectionTitle('Privacy & safety'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KinfitColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KinfitColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Camera processing',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 6),
                Text(
                  'Camera frames and detected pose landmarks are processed on this device. KinFit does not upload original video or pose data. MediaPipe may send Google task, app version, and performance usage metrics.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                Divider(height: 25),
                Text(
                  'Movement guidance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 6),
                Text(
                  'KinFit is not a medical device and does not diagnose or replace advice from a healthcare professional.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'KinFit • Development build',
            textAlign: TextAlign.center,
            style: TextStyle(color: KinfitColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (user == null)
            _accountButton(
              context,
              label: 'Sign in or create account',
              icon: Icons.login_rounded,
              onPressed: () => context.push('/auth/login'),
            )
          else
            _accountButton(
              context,
              label: 'Sign out',
              icon: Icons.logout_rounded,
              onPressed: _signOut,
            ),
        ],
      ),
    );
  }

  Widget _accountButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoButton(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [KinfitIcon(icon), const SizedBox(width: 8), Text(label)],
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: KinfitIcon(icon),
      label: Text(label),
    );
  }
}

class _PreferenceToggle extends StatelessWidget {
  const _PreferenceToggle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            KinfitIcon(icon, color: KinfitColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            CupertinoSwitch(
              value: value,
              activeTrackColor: KinfitColors.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      );
    }
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: KinfitIcon(icon),
    );
  }
}
