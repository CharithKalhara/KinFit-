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
    final theme = Theme.of(context);
    return KinfitScaffold(
      appBar: KinfitAppBar(
        title: const Text('Exercise guide'),
        useCupertino: theme.platform == TargetPlatform.iOS,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(16) / 16;
                  final room = constraints.maxHeight / textScale;
                  // Give larger text and short viewports room by removing the
                  // decorative artwork before reducing the size of the card.
                  final artSize = switch (room) {
                    >= 510 => 112.0,
                    >= 410 => 72.0,
                    _ => 0.0,
                  };
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: _workoutCard(context, artSize),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _workoutCard(BuildContext context, double artSize) {
    final text = Theme.of(context).textTheme;
    final number = exercises.indexWhere((item) => item.id == exercise.id) + 1;
    final compact = artSize == 0;
    final borderRadius = BorderRadius.circular(24);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KinfitColors.surface,
        borderRadius: borderRadius,
        border: Border.all(color: KinfitColors.line),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: KinfitColors.header,
              child: Padding(
                padding: EdgeInsets.all(compact ? 16 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (artSize > 0)
                      Center(
                        child: ExerciseArtwork(
                          exerciseId: exercise.id,
                          size: artSize,
                        ),
                      ),
                    if (number > 0) ...[
                      Text(
                        'Workout ${number.toString().padLeft(2, '0')}',
                        style: text.labelLarge?.copyWith(
                          color: KinfitColors.headerHighlight,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        exercise.name,
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 16 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(exercise.description, style: text.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    '${exercise.focus} · ${exercise.duration}',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    exercise.modes.contains(UserMode.ncd)
                        ? 'Follow your clinician’s guidance. Stop if you feel pain or dizziness.'
                        : 'Stop if you feel pain or dizziness.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Start workout',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () =>
                        context.push('/workout/${exercise.id}?start=1'),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Opens the camera for movement tracking.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: KinfitColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
