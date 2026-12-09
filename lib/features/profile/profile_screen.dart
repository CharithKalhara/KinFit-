import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_settings.dart';
import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) => AppPage(title: 'Profile & settings', child: ListView(padding: const EdgeInsets.all(22), children: [
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: const Row(children: [
      CircleAvatar(radius: 27, backgroundColor: Color(0xFFE3EEE7), child: Icon(Icons.person_outline, color: KinfitColors.green, size: 28)), SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Your Kinfit profile', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)), SizedBox(height: 4), Text('Local device profile', style: TextStyle(color: KinfitColors.muted))])])),
    const SizedBox(height: 24), const SectionTitle('Preferences'), const SizedBox(height: 9),
    AnimatedBuilder(animation: appSettings, builder: (context, _) => Column(children: [
      SwitchListTile(value: appSettings.voiceFeedback, onChanged: appSettings.setVoiceFeedback, title: const Text('Voice guidance'), subtitle: const Text('Spoken cues during movement'), secondary: const Icon(Icons.volume_up_outlined)),
      SwitchListTile(value: appSettings.largeText, onChanged: appSettings.setLargeText, title: const Text('Larger text'), subtitle: const Text('Use more readable text sizes'), secondary: const Icon(Icons.text_fields)),
    ])),
    const SizedBox(height: 16), const SectionTitle('Privacy & safety'), const SizedBox(height: 10),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Camera processing', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 6), Text('Camera frames and detected pose landmarks are processed on this device. Kinfit does not upload original video or pose data. MediaPipe may send Google task, app version, and performance usage metrics.', style: TextStyle(color: KinfitColors.muted, height: 1.4)),
      Divider(height: 25), Text('Movement guidance', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 6), Text('Kinfit is not a medical device and does not diagnose or replace advice from a healthcare professional.', style: TextStyle(color: KinfitColors.muted, height: 1.4))])),
    const SizedBox(height: 20), const Text('Kinfit  ·  Development build', textAlign: TextAlign.center, style: TextStyle(color: KinfitColors.muted, fontSize: 12)),
    const SizedBox(height: 16), OutlinedButton.icon(onPressed: () => context.push('/auth/login'), icon: const Icon(Icons.login_rounded), label: const Text('Sign in or create account')),
  ]));
}
