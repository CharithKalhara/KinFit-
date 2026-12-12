import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class WorkoutRecord {
  const WorkoutRecord({
    required this.name,
    required this.repetitions,
    required this.seconds,
    required this.date,
  });
  final String name, date;
  final int repetitions, seconds;
  Map<String, Object> toJson() => {
    'name': name,
    'repetitions': repetitions,
    'seconds': seconds,
    'date': date,
  };
  factory WorkoutRecord.fromJson(Map<String, dynamic> json) => WorkoutRecord(
    name: json['name'] as String,
    repetitions: json['repetitions'] as int,
    seconds: json['seconds'] as int,
    date: json['date'] as String,
  );
}

class WorkoutHistory {
  static const _key = 'kinfit.workouts.v1';
  static Future<List<WorkoutRecord>> read(String? accountUid) async {
    if (accountUid == null) return [];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_key.$accountUid');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => WorkoutRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return [];
    }
  }

  static Future<void> save(String accountUid, WorkoutRecord record) async {
    final records = await read(accountUid);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_key.$accountUid',
      jsonEncode(
        [record, ...records].take(100).map((e) => e.toJson()).toList(),
      ),
    );
  }
}
