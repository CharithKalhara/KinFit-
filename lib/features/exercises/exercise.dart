import 'package:flutter/material.dart';

enum UserMode { general, supportive, ncd }

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.focus,
    required this.duration,
    required this.icon,
    required this.iosSymbol,
    required this.instructions,
    required this.modes,
    required this.targetReps,
  });

  final String id, name, description, focus, duration;
  final IconData icon;
  final String iosSymbol;
  final List<String> instructions;
  final List<UserMode> modes;
  final int targetReps;
}

const exercises = <Exercise>[
  Exercise(
    id: 'squat',
    name: 'Squat',
    description: 'Build strength through a controlled sit-back and stand.',
    focus: 'Legs · Glutes',
    duration: '8 min',
    icon: Icons.fitness_center,
    iosSymbol: 'figure.strengthtraining.traditional',
    instructions: [
      'Stand with feet about shoulder-width apart.',
      'Keep your chest lifted and sit your hips back.',
      'Lower only as far as feels comfortable, then stand tall.',
    ],
    modes: [UserMode.general],
    targetReps: 10,
  ),
  Exercise(
    id: 'knee-raise',
    name: 'Standing knee raise',
    description: 'A steady balance and mobility movement.',
    focus: 'Core · Hips',
    duration: '6 min',
    icon: Icons.directions_walk,
    iosSymbol: 'figure.walk',
    instructions: [
      'Stand tall near a stable support if you need one.',
      'Lift one knee gently, without leaning back.',
      'Lower with control and alternate sides.',
    ],
    modes: [UserMode.general, UserMode.supportive],
    targetReps: 8,
  ),
  Exercise(
    id: 'chair-stand',
    name: 'Chair stand',
    description: 'Practice rising from a stable chair at your own pace.',
    focus: 'Legs · Mobility',
    duration: '5 min',
    icon: Icons.chair_alt,
    iosSymbol: 'figure.seated.side',
    instructions: [
      'Use a stable chair against a wall.',
      'Sit near the front, feet flat and slightly behind your knees.',
      'Lean forward gently, stand, then sit down slowly.',
    ],
    modes: [UserMode.supportive],
    targetReps: 5,
  ),
  Exercise(
    id: 'bicep-curl',
    name: 'Standing bicep curl',
    description:
        'Bend and straighten your arms with a light, comfortable range of motion.',
    focus: 'Arms · Strength',
    duration: '6 min',
    icon: Icons.fitness_center,
    iosSymbol: 'dumbbell',
    instructions: [
      'Stand or sit tall with a light weight or empty hands.',
      'Keep your elbows close to your sides and curl your hands toward your shoulders.',
      'Lower your hands slowly until your arms are comfortably straight.',
    ],
    modes: [UserMode.general, UserMode.supportive],
    targetReps: 10,
  ),
  Exercise(
    id: 'wall-push-up',
    name: 'Wall push-up',
    description:
        'Build upper-body strength with a supported push against a wall.',
    focus: 'Arms · Chest',
    duration: '5 min',
    icon: Icons.sports_gymnastics_rounded,
    iosSymbol: 'figure.strengthtraining.functional',
    instructions: [
      'Stand facing a wall and place your palms at chest height.',
      'Keep your body comfortably straight and bend your elbows toward the wall.',
      'Press gently through your hands to return to the starting position.',
    ],
    modes: [UserMode.general, UserMode.supportive],
    targetReps: 8,
  ),
  Exercise(
    id: 'push-up',
    name: 'Push-up',
    description:
        'Build upper-body strength with controlled repetitions at a comfortable level.',
    focus: 'Arms · Chest · Core',
    duration: '5 min',
    icon: Icons.fitness_center,
    iosSymbol: 'figure.strengthtraining.functional',
    instructions: [
      'Start in a stable high-plank position, or use your knees for support.',
      'Keep your body comfortably aligned and bend your elbows to lower.',
      'Press through your hands to return to the start; use a range that feels comfortable.',
    ],
    modes: [UserMode.general],
    targetReps: 8,
  ),
  Exercise(
    id: 'seated-knee-extension',
    name: 'Seated knee extension',
    description:
        'Straighten one knee at a time while sitting in a stable chair.',
    focus: 'Legs · Mobility',
    duration: '5 min',
    icon: Icons.chair_alt,
    iosSymbol: 'figure.seated.side',
    instructions: [
      'Sit toward the front of a stable chair with both feet on the floor.',
      'Straighten one knee only as far as feels comfortable.',
      'Lower your foot with control and repeat on the other side.',
    ],
    modes: [UserMode.general, UserMode.supportive, UserMode.ncd],
    targetReps: 8,
  ),
  Exercise(
    id: 'seated-hip-march',
    name: 'Seated hip march',
    description: 'Practice a gentle knee lift from a stable chair.',
    focus: 'Hips / Mobility',
    duration: '3 min',
    icon: Icons.directions_walk,
    iosSymbol: 'figure.seated.side',
    instructions: [
      'Sit upright in a stable chair with both feet flat.',
      'Lift one knee a comfortable amount and lower it slowly.',
      'Follow the range and number of repetitions your clinician recommends.',
    ],
    modes: [UserMode.ncd],
    targetReps: 5,
  ),
  Exercise(
    id: 'seated-elbow-bend',
    name: 'Seated elbow bend',
    description: 'Gently bend and straighten one elbow without weights.',
    focus: 'Elbows / Mobility',
    duration: '3 min',
    icon: Icons.fitness_center,
    iosSymbol: 'figure.seated.side',
    instructions: [
      'Sit in a stable chair with your arm relaxed beside you.',
      'Keep your elbow near your side and bring your hand toward your shoulder.',
      'Lower your hand slowly, using the range your clinician recommends.',
    ],
    modes: [UserMode.ncd],
    targetReps: 5,
  ),
];
