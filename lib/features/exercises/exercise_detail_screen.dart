import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import 'exercise.dart';
import 'workout_number.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) => KinfitScaffold(
    appBar: KinfitAppBar(
      title: const Text('Exercise guide'),
      useCupertino: Theme.of(context).platform == TargetPlatform.iOS,
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        children: [
          Container(
            height: 170,
            decoration: BoxDecoration(
              color: KinfitColors.softSurface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: WorkoutNumber(
                number: exercises.indexOf(exercise) + 1,
                exerciseId: exercise.id,
                size: 140,
                semanticLabel: exercise.name,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(exercise.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            exercise.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(icon: Icons.accessibility_new, label: exercise.focus),
              InfoPill(
                icon: Icons.schedule,
                label: exercise.duration,
                color: KinfitColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 25),
          const SectionTitle('How to move'),
          const SizedBox(height: 12),
          ...exercise.instructions.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: KinfitColors.softSurface,
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                        color: KinfitColors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: KinfitColors.alertSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Stop if you feel pain, dizziness, or unusual discomfort. Follow guidance from your healthcare professional.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: KinfitColors.ink,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 23),
          PrimaryButton(
            label: 'Prepare workout',
            onPressed: () => context.push('/workout/${exercise.id}'),
          ),
        ],
      ),
    ),
  );
}
