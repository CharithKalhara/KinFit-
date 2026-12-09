import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Uses SF-style Cupertino symbols on iOS and the app's Material icon set on
/// Android and other platforms.
class KinfitIcon extends StatelessWidget {
  const KinfitIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static final Map<int, IconData> _iosIcons = {
    Icons.accessibility_new.codePoint: CupertinoIcons.person_2,
    Icons.accessibility_new_rounded.codePoint: CupertinoIcons.person_2,
    Icons.arrow_forward.codePoint: CupertinoIcons.arrow_right,
    Icons.arrow_forward_ios_rounded.codePoint: CupertinoIcons.chevron_forward,
    Icons.arrow_forward_rounded.codePoint: CupertinoIcons.arrow_right,
    Icons.bolt_rounded.codePoint: CupertinoIcons.bolt_fill,
    Icons.camera_alt_outlined.codePoint: CupertinoIcons.camera,
    Icons.cameraswitch_outlined.codePoint: CupertinoIcons.camera_rotate,
    Icons.center_focus_strong_rounded.codePoint: CupertinoIcons.viewfinder,
    Icons.chair_alt.codePoint: CupertinoIcons.sportscourt,
    Icons.chair_alt_rounded.codePoint: CupertinoIcons.sportscourt,
    Icons.check.codePoint: CupertinoIcons.checkmark,
    Icons.check_circle_outline.codePoint: CupertinoIcons.checkmark_circle,
    Icons.check_circle_outline_rounded.codePoint:
        CupertinoIcons.checkmark_circle,
    Icons.chevron_right.codePoint: CupertinoIcons.chevron_forward,
    Icons.circle.codePoint: CupertinoIcons.circle_fill,
    Icons.close_rounded.codePoint: CupertinoIcons.xmark,
    Icons.directions_walk.codePoint: CupertinoIcons.person_2,
    Icons.favorite_outline.codePoint: CupertinoIcons.heart,
    Icons.favorite_outline_rounded.codePoint: CupertinoIcons.heart,
    Icons.fitness_center.codePoint: CupertinoIcons.sportscourt,
    Icons.grid_view_rounded.codePoint: CupertinoIcons.square_grid_2x2,
    Icons.house.codePoint: CupertinoIcons.house,
    Icons.info_outline.codePoint: CupertinoIcons.info,
    Icons.insights_rounded.codePoint: CupertinoIcons.chart_bar,
    Icons.lock_outline.codePoint: CupertinoIcons.lock,
    Icons.lock_outline_rounded.codePoint: CupertinoIcons.lock,
    Icons.login_rounded.codePoint: CupertinoIcons.arrow_right_to_line,
    Icons.logout_rounded.codePoint: CupertinoIcons.arrow_right_to_line,
    Icons.mail_outline.codePoint: CupertinoIcons.envelope,
    Icons.pause_rounded.codePoint: CupertinoIcons.pause,
    Icons.person.codePoint: CupertinoIcons.person,
    Icons.person_outline.codePoint: CupertinoIcons.person,
    Icons.person_outline_rounded.codePoint: CupertinoIcons.person,
    Icons.play_arrow_rounded.codePoint: CupertinoIcons.play_arrow,
    Icons.radio_button_checked.codePoint: CupertinoIcons.circle_fill,
    Icons.radio_button_unchecked.codePoint: CupertinoIcons.circle,
    Icons.schedule.codePoint: CupertinoIcons.timer,
    Icons.shield_outlined.codePoint: CupertinoIcons.shield,
    Icons.sports_gymnastics_rounded.codePoint: CupertinoIcons.sportscourt,
    Icons.stop_rounded.codePoint: CupertinoIcons.stop,
    Icons.text_fields.codePoint: CupertinoIcons.textformat_size,
    Icons.timer_outlined.codePoint: CupertinoIcons.timer,
    Icons.visibility_off_outlined.codePoint: CupertinoIcons.eye_slash,
    Icons.visibility_outlined.codePoint: CupertinoIcons.eye,
    Icons.volume_up_outlined.codePoint: CupertinoIcons.volume_up,
    Icons.wb_sunny_outlined.codePoint: CupertinoIcons.sun_max,
  };

  @override
  Widget build(BuildContext context) {
    final resolved = Theme.of(context).platform == TargetPlatform.iOS
        ? _iosIcons[icon.codePoint] ?? icon
        : icon;
    return Icon(
      resolved,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
