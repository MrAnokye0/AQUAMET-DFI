import 'package:flutter/material.dart';

import '../core/app_theme.dart';

enum BigButtonStyle { primary, green, danger, ghost }

class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = BigButtonStyle.primary,
    this.height = 62,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BigButtonStyle style;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors;
    final Color fg;
    final Color shadow;
    switch (style) {
      case BigButtonStyle.primary:
        colors = const [Color(0xFF1A86B8), Color(0xFF0F5C86)];
        fg = Colors.white;
        shadow = AppTheme.ocean;
      case BigButtonStyle.green:
        colors = const [Color(0xFFA2D857), Color(0xFF6FAE2E)];
        fg = AppTheme.navy;
        shadow = const Color(0xFF6FAE2E);
      case BigButtonStyle.danger:
        colors = const [Color(0xFFE25A5A), Color(0xFFB83232)];
        fg = Colors.white;
        shadow = AppTheme.danger;
      case BigButtonStyle.ghost:
        colors = const [Colors.white, Colors.white];
        fg = AppTheme.ocean;
        shadow = Colors.transparent;
    }
    final radius = BorderRadius.circular(20);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: SizedBox(
        height: height,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: radius,
              border: style == BigButtonStyle.ghost
                  ? Border.all(color: AppTheme.ocean, width: 2)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: shadow.withValues(alpha: 0.45),
                  blurRadius: 20,
                  spreadRadius: -8,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: InkWell(
              onTap: onPressed,
              borderRadius: radius,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: fg, size: 26),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        color: fg,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum SyncState { synced, offline, syncing, failed, waiting }

class SyncChip extends StatelessWidget {
  const SyncChip({super.key, required this.state, this.label});

  final SyncState state;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String text) = switch (state) {
      SyncState.synced => (const Color(0xFFE4F2D0), const Color(0xFF2F5A0B), 'Synced'),
      SyncState.offline => (const Color(0xFFFBEFD8), const Color(0xFF7A4D06), 'Offline'),
      SyncState.syncing => (const Color(0xFFD6E8F2), AppTheme.navy, 'Syncing…'),
      SyncState.failed => (const Color(0xFFFADADA), const Color(0xFF8E1F1F), 'Failed – tap to retry'),
      SyncState.waiting => (const Color(0xFFEEE9DD), const Color(0xFF4A6272), 'Waiting'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label ?? text,
              style: TextStyle(
                color: fg,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: 0.10),
            blurRadius: 28,
            spreadRadius: -8,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 46,
    this.iconColor,
  });

  final IconData icon;
  final Color color;
  final double size;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: iconColor ?? AppTheme.navy, size: size * 0.52),
    );
  }
}

class WaveHero extends StatelessWidget {
  const WaveHero({super.key, required this.child, this.bottomPadding = 74});

  final Widget child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.navy, AppTheme.ocean, Color(0xFF6FBFD6)],
                stops: [0, 0.58, 1],
              ),
            ),
          ),
        ),
        Positioned(
          right: 34,
          top: top + 56,
          child: Container(
            width: 74,
            height: 74,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFFFD58A), Color(0xFFF2A03D), Color(0x00F2A03D)],
                stops: [0, 0.6, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(22, top + 20, 22, bottomPadding),
          child: child,
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: -1,
          height: 44,
          child: CustomPaint(painter: _WavePainter(AppTheme.sand)),
        ),
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * .5)
      ..quadraticBezierTo(w * .125, 0, w * .25, h * .5)
      ..quadraticBezierTo(w * .375, h, w * .5, h * .5)
      ..quadraticBezierTo(w * .625, 0, w * .75, h * .5)
      ..quadraticBezierTo(w * .875, h, w, h * .5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.color != color;
}