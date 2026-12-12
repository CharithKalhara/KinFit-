import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_settings.dart';
import '../../app/native_tab_navigation.dart';
import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import '../exercises/exercise.dart';
import '../exercises/exercise_artwork.dart';
import '../workout/workout_history.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.accountUid, this.ncd = false});
  final String? accountUid;
  final bool ncd;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with RouteAware {
  UserMode _mode = UserMode.general;
  int _tab = 0;
  late Future<List<WorkoutRecord>> _workoutHistory;
  ModalRoute<dynamic>? _route;
  bool? _nativeTabBarVisible;

  @override
  void initState() {
    super.initState();
    _workoutHistory = WorkoutHistory.read(widget.accountUid);
    if (widget.ncd) {
      _mode = UserMode.ncd;
    } else {
      _loadMode();
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      nativeTabChannel.setMethodCallHandler((call) async {
        if (call.method == 'selectTab' && call.arguments is int) {
          _selectTab(call.arguments as int);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) nativeTabRouteObserver.unsubscribe(this);
      _route = route;
      if (route != null) nativeTabRouteObserver.subscribe(this, route);
    }
    _setNativeTabBarVisible(route?.isCurrent ?? false);
  }

  @override
  void didPushNext() => _setNativeTabBarVisible(false);

  @override
  void didPopNext() {
    _setNativeTabBarVisible(true);
    _refreshWorkoutHistory();
  }

  void _refreshWorkoutHistory() {
    if (mounted) {
      setState(() {
        _workoutHistory = WorkoutHistory.read(widget.accountUid);
      });
    }
  }

  void _setNativeTabBarVisible(bool visible) {
    if (defaultTargetPlatform != TargetPlatform.iOS ||
        _nativeTabBarVisible == visible) {
      return;
    }
    _nativeTabBarVisible = visible;
    unawaited(nativeTabChannel.invokeMethod<void>('setTabBarVisible', visible));
  }

  @override
  void dispose() {
    nativeTabRouteObserver.unsubscribe(this);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      nativeTabChannel.setMethodCallHandler(null);
    }
    _setNativeTabBarVisible(false);
    super.dispose();
  }

  void _selectTab(int index, {bool syncNative = false}) {
    if (index < 0 || index > 3) return;
    if (_tab != index) setState(() => _tab = index);
    if (syncNative && defaultTargetPlatform == TargetPlatform.iOS) {
      unawaited(nativeTabChannel.invokeMethod<void>('setSelectedTab', index));
    }
  }

  Future<void> _loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(
      () => _mode = prefs.getString('kinfit.mode') == 'supportive'
          ? UserMode.supportive
          : UserMode.general,
    );
  }

  Future<void> _selectMode(UserMode mode) async {
    setState(() => _mode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('kinfit.mode', mode.name);
    if (mode == UserMode.supportive) await appSettings.setLargeText(true);
  }

  Future<void> _showModePicker(BuildContext context) async {
    final selected = await showCupertinoModalPopup<UserMode>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Choose your movement mode'),
        actions: [
          CupertinoActionSheetAction(
            isDefaultAction: _mode == UserMode.general,
            onPressed: () => Navigator.pop(context, UserMode.general),
            child: const Text('General fitness'),
          ),
          CupertinoActionSheetAction(
            isDefaultAction: _mode == UserMode.supportive,
            onPressed: () => Navigator.pop(context, UserMode.supportive),
            child: const Text('Supported movement'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (selected != null) await _selectMode(selected);
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Today', 'Move library', 'Your progress', 'Profile'];
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final page = _tab == 0 ? _home(context) : _secondary(context, titles[_tab]);
    return KinfitScaffold(
      appBar: KinfitAppBar(
        leadingTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KinfitLogoMark(size: 34, cornerRadius: 9),
            const SizedBox(width: 8),
            Text(
              'KinFit',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 18,
                letterSpacing: -.35,
              ),
            ),
          ],
        ),
        actions: [
          if (Theme.of(context).platform == TargetPlatform.iOS)
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.push('/profile'),
              child: const KinfitIcon(Icons.person_outline),
            )
          else
            IconButton(
              tooltip: 'Profile',
              onPressed: () => context.push('/profile'),
              icon: CircleAvatar(
                radius: 17,
                backgroundColor: KinfitColors.softSurface,
                child: KinfitIcon(
                  Icons.person_outline,
                  color: KinfitColors.green,
                  size: 20,
                ),
              ),
            ),
        ],
        useCupertino: Theme.of(context).platform == TargetPlatform.iOS,
      ),
      body: Padding(
        // The UIKit row is 49 pt. Leave breathing room for its floating
        // glass edge above the device safe area handled by KinfitScaffold.
        padding: EdgeInsets.only(bottom: isIOS ? 61 : 0),
        child: page,
      ),
      bottomNavigationBar: isIOS
          ? null
          : NavigationBar(
              height: 68,
              selectedIndex: _tab,
              onDestinationSelected: (v) => _selectTab(v),
              destinations: const [
                NavigationDestination(
                  icon: KinfitIcon(Icons.grid_view_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: KinfitIcon(Icons.sports_gymnastics_rounded),
                  label: 'Exercises',
                ),
                NavigationDestination(
                  icon: KinfitIcon(Icons.insights_rounded),
                  label: 'Progress',
                ),
                NavigationDestination(
                  icon: KinfitIcon(Icons.person_outline_rounded),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }

  Widget _home(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
    children: [
      Text(
        _todayLabel,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: KinfitColors.muted,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      Text('Today', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(
        widget.ncd
            ? 'Gentle movement, guided at your pace.'
            : 'Your in-room movement coach, ready when you are.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 20),
      _modeCard(),
      const SizedBox(height: 22),
      if (widget.ncd) ...[
        _checkinCard(context),
        const SizedBox(height: 10),
        Text(
          'Follow your clinician’s exercise plan and use only the movements they recommend.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
      ],
      _activityStats(),
      const SizedBox(height: 24),
      if (_mode == UserMode.supportive) ...[
        _checkinCard(context),
        const SizedBox(height: 12),
        _testCard(context),
        const SizedBox(height: 25),
      ],
      SectionTitle(
        'Ready when you are',
        trailing: KinfitTextButton(
          label: 'See all',
          onPressed: () => _selectTab(1, syncNative: true),
        ),
      ),
      const SizedBox(height: 12),
      ...exercises
          .where((e) => e.modes.contains(_mode))
          .map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _exerciseTile(context, e),
            ),
          ),
      const SizedBox(height: 13),
      _privacyNote(),
    ],
  );

  Widget _activityStats() => FutureBuilder<List<WorkoutRecord>>(
    future: _workoutHistory,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting &&
          !snapshot.hasData) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(child: KinfitProgressIndicator()),
        );
      }
      if (snapshot.hasError) {
        return const Text('Activity history is unavailable.');
      }
      final records = snapshot.data ?? const <WorkoutRecord>[];
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final dated = records
          .map(
            (record) => (
              record: record,
              date: DateTime.tryParse(record.date)?.toLocal(),
            ),
          )
          .where((entry) => entry.date != null)
          .toList();
      final thisWeek = dated.where((entry) {
        final day = DateTime(
          entry.date!.year,
          entry.date!.month,
          entry.date!.day,
        );
        return !day.isBefore(weekStart) &&
            day.isBefore(weekStart.add(const Duration(days: 7)));
      }).toList();
      final activeDays = dated
          .map(
            (entry) =>
                DateTime(entry.date!.year, entry.date!.month, entry.date!.day),
          )
          .toSet();
      var streak = 0;
      var streakDay = activeDays.contains(today)
          ? today
          : today.subtract(const Duration(days: 1));
      while (activeDays.contains(streakDay)) {
        streak++;
        streakDay = streakDay.subtract(const Duration(days: 1));
      }
      final sessions = thisWeek.length;
      final reps = thisWeek.fold<int>(
        0,
        (total, entry) => total + entry.record.repetitions,
      );
      final seconds = thisWeek.fold<int>(
        0,
        (total, entry) => total + entry.record.seconds,
      );
      final activeTime = seconds < 60
          ? '$seconds sec'
          : seconds < 3600
          ? '${seconds ~/ 60} min'
          : '${seconds ~/ 3600}h ${(seconds % 3600) ~/ 60}m';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Your activity'),
          const SizedBox(height: 4),
          Text('This week', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final metricWidth = MediaQuery.textScalerOf(context).scale(124);
              final columns = constraints.maxWidth >= 4 * metricWidth + 30
                  ? 4
                  : constraints.maxWidth >= 2 * metricWidth + 10
                  ? 2
                  : 1;
              final gap = 10.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              final metrics = [
                ('Sessions', '$sessions', Icons.fitness_center_rounded),
                ('Repetitions', '$reps', Icons.repeat_rounded),
                ('Active time', activeTime, Icons.timer_outlined),
                (
                  'Current streak',
                  '$streak ${streak == 1 ? 'day' : 'days'}',
                  Icons.local_fire_department_outlined,
                ),
              ];
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final metric in metrics)
                    SizedBox(
                      width: width,
                      child: _statCard(metric.$1, metric.$2, metric.$3),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _weekSummary(context, weekStart, today, activeDays),
        ],
      );
    },
  );

  Widget _weekSummary(
    BuildContext context,
    DateTime weekStart,
    DateTime today,
    Set<DateTime> activeDays,
  ) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final week = List.generate(
      weekdays.length,
      (index) =>
          DateTime(weekStart.year, weekStart.month, weekStart.day + index),
    );
    final workedOut = week.where(activeDays.contains).length;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: KinfitColors.softSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$workedOut active ${workedOut == 1 ? 'day' : 'days'} this week',
            style: text.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, date) in week.indexed)
                Semantics(
                  label:
                      '${weekdays[index]}${date == today ? ', today' : ''}: '
                      '${activeDays.contains(date) ? 'workout completed' : 'no workout'}',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: activeDays.contains(date)
                          ? KinfitColors.green
                          : KinfitColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: date == today
                            ? KinfitColors.green
                            : KinfitColors.line,
                      ),
                    ),
                    child: Text(
                      weekdays[index],
                      style: text.labelMedium?.copyWith(
                        color: activeDays.contains(date)
                            ? Colors.white
                            : KinfitColors.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) => Container(
    constraints: const BoxConstraints(minHeight: 116),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: KinfitColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: KinfitColors.softSurface,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: KinfitIcon(icon, color: KinfitColors.green, size: 18),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -.45,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: KinfitColors.muted),
        ),
      ],
    ),
  );

  Widget _modeCard() => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: KinfitColors.isDark
          ? KinfitColors.raisedSurface
          : const Color(0xFF1A382F),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: KinfitIcon(
            _mode == UserMode.general
                ? Icons.bolt_rounded
                : Icons.favorite_outline,
            color: KinfitColors.lime,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (_mode) {
                  UserMode.general => 'General fitness',
                  UserMode.supportive => 'Supported movement',
                  UserMode.ncd => 'Arthritis support',
                },
                style: const TextStyle(
                  color: KinfitColors.lime,
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                switch (_mode) {
                  UserMode.general => 'Movement and strength',
                  UserMode.supportive => 'Gentle workouts',
                  UserMode.ncd => 'Access approved',
                },
                style: TextStyle(
                  color: KinfitColors.isDark ? KinfitColors.ink : Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (!widget.ncd)
          Theme.of(context).platform == TargetPlatform.iOS
              ? CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  onPressed: () => _showModePicker(context),
                  child: KinfitIcon(
                    Icons.more_horiz,
                    color: KinfitColors.isDark
                        ? KinfitColors.ink
                        : Colors.white,
                  ),
                )
              : PopupMenuButton<UserMode>(
                  tooltip: 'Change mode',
                  iconColor: KinfitColors.isDark
                      ? KinfitColors.ink
                      : Colors.white,
                  onSelected: (value) => unawaited(_selectMode(value)),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: UserMode.general,
                      child: Text('General fitness'),
                    ),
                    PopupMenuItem(
                      value: UserMode.supportive,
                      child: Text('Supported movement'),
                    ),
                  ],
                ),
      ],
    ),
  );

  String get _todayLabel {
    const weekdays = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];
    final today = DateTime.now();
    return '${weekdays[today.weekday - 1]}, ${months[today.month - 1]} ${today.day}';
  }

  Widget _checkinCard(BuildContext context) => KinfitTap(
    onTap: () => context.push('/check-in'),
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: KinfitColors.alertSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const KinfitIcon(Icons.wb_sunny_outlined, color: Color(0xFFAB6C28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How are you feeling today?',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: KinfitColors.ink,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'A quick check-in before you begin.',
                  style: TextStyle(color: KinfitColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const KinfitIcon(
            Icons.arrow_forward_ios_rounded,
            size: 15,
            color: Color(0xFFAB6C28),
          ),
        ],
      ),
    ),
  );

  Widget _testCard(BuildContext context) => KinfitTap(
    onTap: () => context.push('/chair-stand-test'),
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: KinfitColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: KinfitColors.line),
      ),
      child: Row(
        children: [
          const KinfitIcon(Icons.timer_outlined, color: KinfitColors.green),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '30-second chair stand test',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: KinfitColors.ink,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'A timed activity measurement',
                  style: TextStyle(color: KinfitColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const KinfitIcon(Icons.chevron_right, color: KinfitColors.green),
        ],
      ),
    ),
  );

  Widget _exerciseTile(BuildContext context, Exercise exercise) => Container(
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: KinfitTap(
      onTap: () => context.push('/exercise/${exercise.id}'),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: KinfitColors.line),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            ExerciseArtwork(exerciseId: exercise.id, size: 56),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: TextStyle(
                      color: KinfitColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(exercises.indexOf(exercise) + 1).toString().padLeft(2, '0')}'
                    ' · ${exercise.focus} · ${exercise.duration}',
                    style: TextStyle(color: KinfitColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const KinfitIcon(
              Icons.arrow_forward_rounded,
              color: KinfitColors.green,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _privacyNote() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KinfitIcon(Icons.shield_outlined, color: KinfitColors.green, size: 19),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Your camera stays on your device. KinFit is a movement companion, not a medical service.',
            style: TextStyle(
              color: KinfitColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _secondary(BuildContext context, String title) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 18),
      if (_tab == 1)
        ...exercises
            .where((e) => e.modes.contains(_mode))
            .map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _exerciseTile(context, e),
              ),
            ),
      if (_tab == 2)
        FutureBuilder<List<WorkoutRecord>>(
          future: _workoutHistory,
          builder: (context, snapshot) {
            final records = snapshot.data ?? [];
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: KinfitProgressIndicator());
            }
            if (records.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: KinfitColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const KinfitIcon(
                      Icons.insights_rounded,
                      color: KinfitColors.green,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your progress starts here',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Complete a monitored session and it will appear here. Workout records stay on this device.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: KinfitColors.isDark
                        ? KinfitColors.raisedSurface
                        : const Color(0xFF1A382F),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Row(
                    children: [
                      const KinfitIcon(
                        Icons.check_circle_outline,
                        color: KinfitColors.lime,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${records.length} completed ${records.length == 1 ? 'session' : 'sessions'}',
                          softWrap: true,
                          style: TextStyle(
                            color: KinfitColors.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...records.map(
                  (record) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: KinfitColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const KinfitIcon(
                              Icons.sports_gymnastics_rounded,
                              color: KinfitColors.green,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                record.name,
                                softWrap: true,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _recordMetric('${record.repetitions} reps'),
                            _recordMetric('${record.seconds}s'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatRecordDate(record.date),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: KinfitColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      if (_tab == 3)
        Theme.of(context).platform == TargetPlatform.iOS
            ? KinfitTap(
                onTap: () => context.push('/profile'),
                borderRadius: BorderRadius.circular(13),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: KinfitColors.surface,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      KinfitIcon(
                        Icons.person_outline,
                        color: KinfitColors.green,
                      ),
                      SizedBox(width: 11),
                      Expanded(child: Text('Profile & settings')),
                      KinfitIcon(
                        Icons.chevron_right,
                        color: KinfitColors.muted,
                      ),
                    ],
                  ),
                ),
              )
            : ListTile(
                leading: const KinfitIcon(Icons.person_outline),
                title: const Text('Profile & settings'),
                trailing: const KinfitIcon(Icons.chevron_right),
                onTap: () => context.push('/profile'),
              ),
    ],
  );

  Widget _recordMetric(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: KinfitColors.softSurface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: KinfitColors.green,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  String _formatRecordDate(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hour:$minute $period';
  }
}
