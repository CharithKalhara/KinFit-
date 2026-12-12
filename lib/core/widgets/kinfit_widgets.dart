import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../../app/theme.dart';
import 'platform_icon.dart';

export 'platform_icon.dart' show KinfitIcon;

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
    child: Transform.scale(
      scale: 1.25,
      child: Image.asset(
        'assets/brand/kinfit-site-icon.png',
        fit: BoxFit.cover,
      ),
    ),
  );
}

class KinfitTap extends StatelessWidget {
  const KinfitTap({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius,
  });

  final VoidCallback? onTap;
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
        foregroundColor: KinfitColors.accent,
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
        width: double.infinity,
        child: CupertinoButton(
          onPressed: onPressed,
          color: KinfitColors.brandOrange,
          foregroundColor: onPressed == null
              ? KinfitColors.muted
              : KinfitColors.onBrandOrange,
          minimumSize: const Size(44, 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: BorderRadius.circular(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KinfitIcon(icon ?? Icons.arrow_forward_rounded),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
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
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: KinfitIcon(icon ?? Icons.arrow_forward_rounded),
        label: Text(label, textAlign: TextAlign.center),
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            fontFamily: Theme.of(context).platform == TargetPlatform.iOS
                ? 'CupertinoSystemText'
                : null,
          ),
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
  Widget? get _flexibleTrailing =>
      trailing == null ? null : Flexible(child: trailing!);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      ?_flexibleTrailing,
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
      actions: [?action],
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
    final pageBody = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: body,
      ),
    );
    if (Theme.of(context).platform != TargetPlatform.iOS) {
      return Scaffold(
        appBar: pageBar,
        body: pageBody,
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor,
      );
    }

    return CupertinoPageScaffold(
      navigationBar: pageBar is KinfitAppBar
          ? pageBar.cupertinoNavigationBar
          : null,
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      // The dashboard reserves its own space for the window's UIKit tab bar.
      // Other routes only consume the device safe area.
      child: DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyMedium!,
        child: SafeArea(bottom: true, child: pageBody),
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
    this.leadingTitle = false,
    this.backgroundColor,
  });

  final Widget title;
  final List<Widget> actions;
  final bool useCupertino;
  final bool leadingTitle;
  final Color? backgroundColor;

  @override
  Size get preferredSize => Size.fromHeight(useCupertino ? 44 : kToolbarHeight);

  ObstructingPreferredSizeWidget get cupertinoNavigationBar =>
      CupertinoNavigationBar(
        leading: leadingTitle ? title : null,
        middle: leadingTitle ? null : title,
        trailing: actions.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: actions),
        backgroundColor: backgroundColor ?? KinfitColors.surface,
        enableBackgroundFilterBlur: false,
        border: Border(
          bottom: BorderSide(color: KinfitColors.line, width: .35),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (useCupertino) {
      return cupertinoNavigationBar;
    }
    return AppBar(
      title: title,
      actions: actions,
      backgroundColor: backgroundColor,
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.color = KinfitColors.primary,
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
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
