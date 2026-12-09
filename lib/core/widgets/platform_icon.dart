import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/native_tab_navigation.dart';

/// Renders system SF Symbols through UIKit on iOS and Material Icons on Android.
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

  static final Map<int, String> _iosSymbols = {
    Icons.accessibility_new.codePoint: 'figure.stand',
    Icons.accessibility_new_rounded.codePoint: 'figure.stand',
    Icons.arrow_forward.codePoint: 'arrow.right',
    Icons.arrow_forward_ios_rounded.codePoint: 'chevron.right',
    Icons.arrow_forward_rounded.codePoint: 'arrow.right',
    Icons.bolt_rounded.codePoint: 'bolt.fill',
    Icons.camera_alt_outlined.codePoint: 'camera',
    Icons.cameraswitch_outlined.codePoint: 'camera.rotate',
    Icons.center_focus_strong_rounded.codePoint: 'viewfinder',
    Icons.chair_alt.codePoint: 'figure.seated.side',
    Icons.chair_alt_rounded.codePoint: 'figure.seated.side',
    Icons.check.codePoint: 'checkmark',
    Icons.check_circle_outline.codePoint: 'checkmark.circle',
    Icons.check_circle_outline_rounded.codePoint: 'checkmark.circle',
    Icons.chevron_right.codePoint: 'chevron.right',
    Icons.circle.codePoint: 'circle.fill',
    Icons.close_rounded.codePoint: 'xmark',
    Icons.directions_walk.codePoint: 'figure.walk',
    Icons.favorite_outline.codePoint: 'heart',
    Icons.favorite_outline_rounded.codePoint: 'heart',
    Icons.fitness_center.codePoint: 'dumbbell',
    Icons.grid_view_rounded.codePoint: 'square.grid.2x2',
    Icons.house.codePoint: 'house',
    Icons.info_outline.codePoint: 'info.circle',
    Icons.insights_rounded.codePoint: 'chart.bar',
    Icons.lock_outline.codePoint: 'lock',
    Icons.lock_outline_rounded.codePoint: 'lock',
    Icons.login_rounded.codePoint: 'rectangle.portrait.and.arrow.right',
    Icons.logout_rounded.codePoint: 'rectangle.portrait.and.arrow.right',
    Icons.mail_outline.codePoint: 'envelope',
    Icons.more_horiz.codePoint: 'ellipsis',
    Icons.pause_rounded.codePoint: 'pause.fill',
    Icons.person.codePoint: 'person',
    Icons.person_outline.codePoint: 'person',
    Icons.person_outline_rounded.codePoint: 'person',
    Icons.play_arrow_rounded.codePoint: 'play.fill',
    Icons.radio_button_checked.codePoint: 'largecircle.fill.circle',
    Icons.radio_button_unchecked.codePoint: 'circle',
    Icons.schedule.codePoint: 'clock',
    Icons.shield_outlined.codePoint: 'shield',
    Icons.sports_gymnastics_rounded.codePoint:
        'figure.strengthtraining.traditional',
    Icons.stop_rounded.codePoint: 'stop.fill',
    Icons.text_fields.codePoint: 'textformat.size',
    Icons.timer_outlined.codePoint: 'timer',
    Icons.visibility_off_outlined.codePoint: 'eye.slash',
    Icons.visibility_outlined.codePoint: 'eye',
    Icons.volume_up_outlined.codePoint: 'speaker.wave.2',
    Icons.wb_sunny_outlined.codePoint: 'sun.max',
  };

  static final Map<int, IconData> _iosFallbacks = {
    Icons.accessibility_new.codePoint: CupertinoIcons.person_2,
    Icons.accessibility_new_rounded.codePoint: CupertinoIcons.person_2,
    Icons.arrow_forward.codePoint: CupertinoIcons.arrow_right,
    Icons.arrow_forward_ios_rounded.codePoint: CupertinoIcons.chevron_forward,
    Icons.arrow_forward_rounded.codePoint: CupertinoIcons.arrow_right,
    Icons.bolt_rounded.codePoint: CupertinoIcons.bolt_fill,
    Icons.camera_alt_outlined.codePoint: CupertinoIcons.camera,
    Icons.cameraswitch_outlined.codePoint: CupertinoIcons.camera_rotate,
    Icons.center_focus_strong_rounded.codePoint: CupertinoIcons.viewfinder,
    Icons.chair_alt.codePoint: CupertinoIcons.person,
    Icons.chair_alt_rounded.codePoint: CupertinoIcons.person,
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
    Icons.fitness_center.codePoint: CupertinoIcons.flame,
    Icons.grid_view_rounded.codePoint: CupertinoIcons.square_grid_2x2,
    Icons.house.codePoint: CupertinoIcons.house,
    Icons.info_outline.codePoint: CupertinoIcons.info,
    Icons.insights_rounded.codePoint: CupertinoIcons.chart_bar,
    Icons.lock_outline.codePoint: CupertinoIcons.lock,
    Icons.lock_outline_rounded.codePoint: CupertinoIcons.lock,
    Icons.login_rounded.codePoint: CupertinoIcons.arrow_right_to_line,
    Icons.logout_rounded.codePoint: CupertinoIcons.arrow_right_to_line,
    Icons.mail_outline.codePoint: CupertinoIcons.envelope,
    Icons.more_horiz.codePoint: CupertinoIcons.ellipsis,
    Icons.pause_rounded.codePoint: CupertinoIcons.pause,
    Icons.person.codePoint: CupertinoIcons.person,
    Icons.person_outline.codePoint: CupertinoIcons.person,
    Icons.person_outline_rounded.codePoint: CupertinoIcons.person,
    Icons.play_arrow_rounded.codePoint: CupertinoIcons.play_arrow,
    Icons.radio_button_checked.codePoint: CupertinoIcons.circle_fill,
    Icons.radio_button_unchecked.codePoint: CupertinoIcons.circle,
    Icons.schedule.codePoint: CupertinoIcons.timer,
    Icons.shield_outlined.codePoint: CupertinoIcons.shield,
    Icons.sports_gymnastics_rounded.codePoint: CupertinoIcons.person_2,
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
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      final symbol = _iosSymbols[icon.codePoint];
      if (symbol != null) {
        final resolvedColor =
            color ??
            IconTheme.of(context).color ??
            CupertinoTheme.of(context).primaryColor;
        final symbolSize = size ?? IconTheme.of(context).size ?? 24;
        return _UIKitSymbol(
          name: symbol,
          fallback: _iosFallbacks[icon.codePoint] ?? icon,
          size: symbolSize,
          color: resolvedColor,
          semanticLabel: semanticLabel,
        );
      }
    }
    return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
  }
}

class _UIKitSymbol extends StatelessWidget {
  const _UIKitSymbol({
    required this.name,
    required this.fallback,
    required this.size,
    required this.color,
    this.semanticLabel,
  });

  final String name;
  final IconData fallback;
  final double size;
  final Color color;
  final String? semanticLabel;

  static final Map<String, Future<Uint8List?>> _imageCache = {};

  Future<Uint8List?> _image() {
    final argb = color.toARGB32();
    final key = '$name:$size:$argb';
    return _imageCache.putIfAbsent(
      key,
      () => nativeIconChannel
          .invokeMethod<Uint8List>('renderSymbol', {
            'name': name,
            'size': size,
            'argb': argb,
          })
          .catchError((_) => null),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: _image(),
    builder: (context, snapshot) {
      final bytes = snapshot.data;
      if (bytes == null) {
        return Icon(
          fallback,
          size: size,
          color: color,
          semanticLabel: semanticLabel,
        );
      }
      return Image.memory(
        bytes,
        width: size,
        height: size,
        semanticLabel: semanticLabel,
        filterQuality: FilterQuality.high,
      );
    },
  );
}
