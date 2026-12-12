import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';

class HealthCheckScreen extends StatefulWidget {
  const HealthCheckScreen({super.key, required this.accountUid});
  final String accountUid;
  @override
  State<HealthCheckScreen> createState() => _HealthCheckScreenState();
}

class _HealthCheckScreenState extends State<HealthCheckScreen> {
  double _pain = 0;
  String? _condition;
  bool _saved = false;
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final day = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString(
      'kinfit.checkin.${widget.accountUid}.$day',
      'pain=${_pain.round()};condition=$_condition',
    );
    if (mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Daily check-in',
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text(
            'How does your body feel today?',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Take a moment to check in before moving.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 27),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: BoxDecoration(
              color: KinfitColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KinfitColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Any discomfort right now?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: KinfitColors.softSurface,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(
                        '${_pain.round()} / 10',
                        style: const TextStyle(
                          color: KinfitColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Theme.of(context).platform == TargetPlatform.iOS
                    ? CupertinoSlider(
                        value: _pain,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        onChanged: (v) => setState(() {
                          _pain = v;
                          _saved = false;
                        }),
                      )
                    : Slider(
                        value: _pain,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: _pain.round().toString(),
                        onChanged: (v) => setState(() {
                          _pain = v;
                          _saved = false;
                        }),
                      ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('None', style: TextStyle(color: KinfitColors.muted)),
                    Text('A lot', style: TextStyle(color: KinfitColors.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const SectionTitle('How are you feeling overall?'),
          const SizedBox(height: 13),
          ...['Good to go', 'Taking it easy', 'Not feeling well'].map(
            (answer) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: KinfitTap(
                onTap: () => setState(() {
                  _condition = answer;
                  _saved = false;
                }),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: KinfitColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _condition == answer
                          ? KinfitColors.primary
                          : KinfitColors.line,
                    ),
                  ),
                  child: Row(
                    children: [
                      KinfitIcon(
                        _condition == answer
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: KinfitColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        answer,
                        style: TextStyle(
                          color: KinfitColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // UI-only prompt threshold; this is not a clinically validated cutoff.
          const SizedBox(height: 15),
          if (_pain >= 7 || _condition == 'Not feeling well')
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: KinfitColors.errorSurface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                'Please follow your healthcare professional’s guidance. Kinfit cannot assess symptoms or advise whether exercise is medically appropriate.',
                style: TextStyle(color: KinfitColors.ink, height: 1.4),
              ),
            ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: _saved ? 'Check-in saved' : 'Save check-in',
            icon: _saved ? Icons.check : Icons.arrow_forward,
            onPressed: _condition == null ? null : _save,
          ),
        ],
      ),
    ),
  );
}
