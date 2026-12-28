import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trip_share_app/theme/design_system.dart';

/// Page scaffold on the cream backdrop, with matching status bar icons.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    this.appBar,
    this.body,
    this.bottomNavigationBar,
    this.extendBody = false,
    this.photoHeader = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  /// The page starts with a photo under the status bar, so use light icons.
  final bool photoHeader;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: photoHeader
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: extendBody,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

/// Real frosted glass: blurs whatever is painted behind it.
///
/// Reserve this for surfaces that float over photos or scrolling content. On a
/// plain backdrop [GlassCard] looks the same and is much cheaper.
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.child,
    this.radius = const BorderRadius.all(Radius.circular(Corners.lg)),
    this.padding = EdgeInsets.zero,
    this.sigma = 18,
    this.tint = const Color(0xC7FFFFFF),
  });

  final Widget child;
  final BorderRadius radius;
  final EdgeInsetsGeometry padding;
  final double sigma;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    // Some web renderers throw engine assertions with BackdropFilter, so web
    // gets a denser tint in place of the blur.
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: kIsWeb ? Color.lerp(tint, const Color(0xFFFFFFFF), 0.3) : tint,
        borderRadius: radius,
        border: Border.all(color: const Color(0x66FFFFFF)),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    return ClipRRect(
      borderRadius: radius,
      child: kIsWeb
          ? panel
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: panel,
            ),
    );
  }
}

/// Fill and border of a [GlassCard], for containers that need their own layout.
BoxDecoration glassBox({
  double radius = Corners.lg,
  Color borderColor = DesignColors.divider,
}) {
  return BoxDecoration(
    color: DesignColors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor),
  );
}

/// White panel for content on the cream backdrop.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.radius = Corners.lg,
    this.borderColor = DesignColors.divider,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return Padding(
      padding: margin,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: glassBox(radius: radius, borderColor: borderColor),
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// The main call to action on a screen.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final foreground = enabled || loading
        ? DesignColors.onPrimary
        : DesignColors.textTertiary;
    final radius = BorderRadius.circular(26);

    return Semantics(
      button: true,
      enabled: enabled,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: enabled
              ? const [
                  BoxShadow(
                    color: Color(0x338A5E38),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              gradient: enabled || loading
                  ? DesignColors.primaryGradient
                  : null,
              color: enabled || loading ? null : DesignColors.secondary,
              borderRadius: radius,
            ),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (loading)
                        SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: foreground,
                          ),
                        )
                      else ...[
                        if (icon != null) ...[
                          Icon(icon, size: 20, color: foreground),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round glass icon button, legible on top of photos.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 19),
      style: IconButton.styleFrom(
        foregroundColor: DesignColors.textPrimary,
        backgroundColor: const Color(0xE6FFFFFF),
        fixedSize: const Size.square(44),
      ),
    );
  }
}

/// Small rounded label. Set [onPhoto] for a frosted white look over photos.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.label,
    this.icon,
    this.color = DesignColors.textPrimary,
    this.onPhoto = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final color = onPhoto ? Colors.white : this.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: onPhoto ? 0.24 : 0.09),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withValues(alpha: onPhoto ? 0.35 : 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tinted square behind a leading icon.
class GlassIconTile extends StatelessWidget {
  const GlassIconTile(this.icon, {super.key, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: DesignColors.secondary,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: DesignColors.primary, size: size * 0.5),
    );
  }
}

/// Centred message for empty, signed-out and error states.
class GlassMessage extends StatelessWidget {
  const GlassMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassIconTile(icon, size: 68),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DesignColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: DesignColors.textSecondary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 22), action!],
            ],
          ),
        ),
      ),
    );
  }
}
