import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../app/theme.dart';
import 'platform_icon.dart';

export 'platform_icon.dart' show KinfitIcon;

/// Floating, icon-only iOS tab bar with a soft selection capsule.
class KinfitIOS26TabBar extends StatelessWidget {
  const KinfitIOS26TabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.icons,
    required this.selectedIcons,
    required this.labels,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<IconData> icons;
  final List<IconData> selectedIcons;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .84),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withValues(alpha: .8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 22,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: List.generate(icons.length, (index) {
              final selected = currentIndex == index;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: labels[index],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(index),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        width: 74,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFEAEAEC)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Icon(
                          selected ? selectedIcons[index] : icons[index],
                          size: 25,
                          color: const Color(0xFF151515),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    ),
  );
}

class KinfitLogoMark extends StatelessWidget {
  const KinfitLogoMark({super.key, this.size = 32, this.cornerRadius = 9});

  final double size;
  final double cornerRadius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(cornerRadius),
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset('assets/brand/kinfit-site-icon.png', fit: BoxFit.cover),
  );
}

class KinfitTap extends StatelessWidget {
  const KinfitTap({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius,
  });

  final VoidCallback onTap;
  final Widget child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        borderRadius: borderRadius ?? BorderRadius.zero,
        pressedOpacity: .68,
        child: child,
      );
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: borderRadius, child: child),
    );
  }
}

class KinfitTextButton extends StatelessWidget {
  const KinfitTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoButton(
        onPressed: onPressed,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        child: Text(label),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}

class KinfitProgressIndicator extends StatelessWidget {
  const KinfitProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS
      ? const CupertinoActivityIndicator()
      : const CircularProgressIndicator();
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return SizedBox(
        height: 54,
        width: double.infinity,
        child: CupertinoButton.filled(
          onPressed: onPressed,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: BorderRadius.circular(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KinfitIcon(
                icon ?? Icons.arrow_forward_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: KinfitIcon(icon ?? Icons.arrow_forward_rounded),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: KinfitColors.green,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      ?trailing,
    ],
  );
}

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => KinfitScaffold(
    appBar: KinfitAppBar(
      title: Text(title),
      actions: [if (action != null) action!],
      useCupertino: Theme.of(context).platform == TargetPlatform.iOS,
    ),
    body: child,
  );
}

/// Uses Cupertino's page surface and safe-area handling on iOS while keeping
/// the Material scaffold used by Android.
class KinfitScaffold extends StatelessWidget {
  const KinfitScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final pageBar = appBar;
    if (Theme.of(context).platform != TargetPlatform.iOS) {
      return Scaffold(
        appBar: pageBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor,
      );
    }

    return CupertinoPageScaffold(
      navigationBar: pageBar is KinfitAppBar
          ? pageBar.cupertinoNavigationBar
          : null,
      backgroundColor:
          backgroundColor ?? CupertinoColors.systemGroupedBackground,
      child: bottomNavigationBar == null
          ? body
          : Column(
              children: [
                Expanded(child: body),
                bottomNavigationBar!,
              ],
            ),
    );
  }
}

/// A single navigation bar that uses native Cupertino navigation on iOS and
/// Material app bars on Android.
class KinfitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KinfitAppBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.useCupertino = false,
  });

  final Widget title;
  final List<Widget> actions;
  final bool useCupertino;

  @override
  Size get preferredSize => Size.fromHeight(useCupertino ? 44 : kToolbarHeight);

  ObstructingPreferredSizeWidget get cupertinoNavigationBar =>
      CupertinoNavigationBar(
        middle: title,
        trailing: actions.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: actions),
        backgroundColor: Colors.white.withValues(alpha: .92),
        border: const Border(
          bottom: BorderSide(color: KinfitColors.line, width: .35),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (useCupertino) {
      return cupertinoNavigationBar;
    }
    return AppBar(title: title, actions: actions);
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.color = KinfitColors.green,
  });
  final IconData icon;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KinfitIcon(icon, color: color, size: 15),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
