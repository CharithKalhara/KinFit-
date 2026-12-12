import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import 'exercise.dart';
import 'exercise_artwork.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = exercises.indexWhere((item) => item.id == exercise.id) + 1;
    return KinfitScaffold(
      appBar: KinfitAppBar(
        title: const Text('Exercise guide'),
        useCupertino: Theme.of(context).platform == TargetPlatform.iOS,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: KinfitColors.softSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: KinfitColors.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (number > 0)
                      Text(
                        'Workout ${number.toString().padLeft(2, '0')}',
                        style: text.labelLarge?.copyWith(
                          color: KinfitColors.ink,
                        ),
                      ),
                    Center(
                      child: ExerciseArtwork(
                        exerciseId: exercise.id,
                        size: 156,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(exercise.name, style: text.headlineMedium),
            ),
            const SizedBox(height: 8),
            Text(exercise.description, style: text.bodyLarge),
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
                    Container(
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: KinfitColors.softSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${entry.key + 1}',
                        style: text.labelLarge?.copyWith(
                          color: KinfitColors.ink,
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
            Text(
              'The camera opens and the session starts once your movement is in view. Camera frames stay on this device.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Start workout',
              icon: Icons.play_arrow_rounded,
              onPressed: () => context.push('/workout/${exercise.id}?start=1'),
            ),
          ],
        ),
      ),
    );
  }
}
