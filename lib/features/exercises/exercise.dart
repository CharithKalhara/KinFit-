import 'package:flutter/material.dart';

enum UserMode { general, supportive }

class Exercise {
  const Exercise({required this.id, required this.name, required this.description,
    required this.focus, required this.duration, required this.icon,
    required this.instructions, required this.modes, required this.targetReps});

  final String id, name, description, focus, duration;
  final IconData icon;
  final List<String> instructions;
  final List<UserMode> modes;
  final int targetReps;
}

const exercises = <Exercise>[
  Exercise(id: 'squat', name: 'Squat', description: 'Build strength through a controlled sit-back and stand.',
    focus: 'Legs · Glutes', duration: '8 min', icon: Icons.fitness_center,
    instructions: ['Stand with feet about shoulder-width apart.', 'Keep your chest lifted and sit your hips back.', 'Lower only as far as feels comfortable, then stand tall.'], modes: [UserMode.general], targetReps: 10),
  Exercise(id: 'knee-raise', name: 'Standing knee raise', description: 'A steady balance and mobility movement.',
    focus: 'Core · Hips', duration: '6 min', icon: Icons.directions_walk,
    instructions: ['Stand tall near a stable support if you need one.', 'Lift one knee gently, without leaning back.', 'Lower with control and alternate sides.'], modes: [UserMode.general, UserMode.supportive], targetReps: 8),
  Exercise(id: 'chair-stand', name: 'Chair stand', description: 'Practice rising from a stable chair at your own pace.',
    focus: 'Legs · Mobility', duration: '5 min', icon: Icons.chair_alt,
    instructions: ['Use a stable chair against a wall.', 'Sit near the front, feet flat and slightly behind your knees.', 'Lean forward gently, stand, then sit down slowly.'], modes: [UserMode.supportive], targetReps: 5),
];

