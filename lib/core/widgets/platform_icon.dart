import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/native_tab_navigation.dart';
import 'kinfit_icon_pack.dart';

/// Renders KinFit glyphs and falls back to the platform icon set.
class KinfitIcon extends StatelessWidget {
  const KinfitIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.iosSymbol,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final String? iosSymbol;

  static final Map<int, String> _iosSymbols = {
    Icons.accessibility_new.codePoint: 'figure.stand',
    Icons.accessibility_new_rounded.codePoint: 'figure.stand',
    Icons.arrow_back_ios_new_rounded.codePoint: 'chevron.left',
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
    Icons.chevron_right_rounded.codePoint: 'chevron.right',
    Icons.circle.codePoint: 'circle.fill',
    Icons.close_rounded.codePoint: 'xmark',
    Icons.cloud_off_outlined.codePoint: 'icloud.slash',
    Icons.dark_mode_outlined.codePoint: 'moon.fill',
    Icons.description_outlined.codePoint: 'doc.text',
    Icons.directions_walk.codePoint: 'figure.walk',
    Icons.directions_run_rounded.codePoint: 'figure.run',
    Icons.favorite_outline.codePoint: 'heart',
    Icons.favorite_outline_rounded.codePoint: 'heart',
    Icons.fitness_center.codePoint: 'dumbbell',
    Icons.fitness_center_rounded.codePoint: 'dumbbell',
    Icons.grid_view_rounded.codePoint: 'square.grid.2x2',
    Icons.house.codePoint: 'house',
    Icons.hourglass_top_rounded.codePoint: 'hourglass',
    Icons.info_outline.codePoint: 'info.circle',
    Icons.info_outline_rounded.codePoint: 'info.circle',
    Icons.insights_rounded.codePoint: 'chart.bar',
    Icons.lock_outline.codePoint: 'lock',
    Icons.lock_outline_rounded.codePoint: 'lock',
    Icons.login_rounded.codePoint: 'rectangle.portrait.and.arrow.right',
    Icons.logout_rounded.codePoint: 'rectangle.portrait.and.arrow.right',
    Icons.local_fire_department_outlined.codePoint: 'flame',
    Icons.mail_outline.codePoint: 'envelope',
    Icons.more_horiz.codePoint: 'ellipsis',
    Icons.pause_rounded.codePoint: 'pause.fill',
    Icons.person.codePoint: 'person',
    Icons.person_outline.codePoint: 'person',
    Icons.person_outline_rounded.codePoint: 'person',
    Icons.play_arrow_rounded.codePoint: 'play.fill',
    Icons.radio_button_checked.codePoint: 'largecircle.fill.circle',
    Icons.radio_button_unchecked.codePoint: 'circle',
    Icons.repeat_rounded.codePoint: 'repeat',
    Icons.schedule.codePoint: 'clock',
    Icons.schedule_rounded.codePoint: 'clock',
    Icons.shield_outlined.codePoint: 'shield',
    Icons.sports_gymnastics_rounded.codePoint:
        'figure.strengthtraining.traditional',
    Icons.stop_rounded.codePoint: 'stop.fill',
    Icons.task_alt_rounded.codePoint: 'checkmark.circle.fill',
    Icons.text_fields.codePoint: 'textformat.size',
    Icons.timer_outlined.codePoint: 'timer',
    Icons.verified_user_outlined.codePoint: 'checkmark.shield',
    Icons.visibility_off_outlined.codePoint: 'eye.slash',
    Icons.visibility_outlined.codePoint: 'eye',
    Icons.volume_up_outlined.codePoint: 'speaker.wave.2',
    Icons.wb_sunny_outlined.codePoint: 'sun.max',
  };

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final glyph = isIOS && iosSymbol != null ? null : KinfitGlyph.forIcon(icon);
    if (glyph != null) {
      final nominalSize = size ?? iconTheme.size ?? 24;
      final glyphSize = iconTheme.applyTextScaling == true
          ? MediaQuery.textScalerOf(context).scale(nominalSize)
          : nominalSize;
      final resolvedColor =
          color ??
          iconTheme.color ??
          (isIOS ? CupertinoTheme.of(context).primaryColor : Colors.black);
      return Semantics(
        label: semanticLabel,
        child: SizedBox.square(
          dimension: glyphSize,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomPaint(
              size: Size.square(glyphSize),
              painter: KinfitGlyphPainter(
                glyph,
                resolvedColor.withValues(
                  alpha: resolvedColor.a * (iconTheme.opacity ?? 1),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (isIOS) {
      final symbol = iosSymbol ?? _iosSymbols[icon.codePoint];
      if (symbol == null) {
        return Semantics(
          label: semanticLabel,
          child: SizedBox(width: size ?? 24, height: size ?? 24),
        );
      } else {
        final resolvedColor =
            color ?? iconTheme.color ?? CupertinoTheme.of(context).primaryColor;
        final symbolSize = size ?? iconTheme.size ?? 24;
        return _UIKitSymbol(
          name: symbol,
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
    required this.size,
    required this.color,
    this.semanticLabel,
  });

  final String name;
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
        return Semantics(
          label: semanticLabel,
          child: SizedBox(width: size, height: size),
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
