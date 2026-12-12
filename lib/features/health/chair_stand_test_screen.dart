import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../exercises/exercise.dart';

const chairStandTestExercise = Exercise(
  id: 'chair-stand-test',
  name: '30-second chair stand test',
  description: 'Count chair stands completed in 30 seconds.',
  focus: 'Leg strength · Mobility',
  duration: '30 sec',
  icon: Icons.chair_alt_rounded,
  iosSymbol: 'figure.seated.side',
  instructions: [
    'Choose a sturdy chair and place it against a wall.',
    'Sit near the front of the seat with both feet flat on the floor.',
    'Keep your arms crossed if comfortable, or use your hands for support.',
    'Stand fully, then sit down with control. Continue at a comfortable pace.',
  ],
  modes: [UserMode.supportive],
  targetReps: 10000,
);

class ChairStandTestScreen extends StatelessWidget {
  const ChairStandTestScreen({super.key});
  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Chair stand test',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
      children: [
        Container(
          height: 144,
          decoration: BoxDecoration(
            color: KinfitColors.softSurface,
            borderRadius: BorderRadius.circular(23),
          ),
          child: const KinfitIcon(
            Icons.chair_alt_rounded,
            color: KinfitColors.primary,
            size: 74,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '30-second chair stand test',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'This activity measures the number of controlled stands you complete in 30 seconds. It is an activity measurement, not a medical assessment.',
          style: TextStyle(color: KinfitColors.muted, height: 1.5),
        ),
        const SizedBox(height: 23),
        const SectionTitle('Before you begin'),
        const SizedBox(height: 12),
        ...chairStandTestExercise.instructions.asMap().entries.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: KinfitColors.softSurface,
                  child: Text(
                    '${item.key + 1}',
                    style: const TextStyle(
                      color: KinfitColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    item.value,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: KinfitColors.alertSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Stop if you experience pain, dizziness, or unusual discomfort. Follow your healthcare professional’s guidance.',
            style: TextStyle(color: KinfitColors.ink, height: 1.4),
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: 'Prepare 30-second test',
          onPressed: () => context.push('/workout/chair-stand-test'),
        ),
      ],
    ),
  );
}
