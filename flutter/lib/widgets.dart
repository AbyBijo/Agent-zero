import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Shared building blocks in the native app's visual language:
/// hairline panels, square corners, monospace labels, no ripple,
/// no blue overlay anywhere.

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor = InkPalette.hairline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: InkPalette.panel,
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class Eyebrow extends StatelessWidget {
  final String text;
  final Color color;
  const Eyebrow(this.text, {super.key, this.color = InkPalette.dim});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TypeScale.label.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class DashRule extends StatelessWidget {
  const DashRule({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 1,
      child: CustomPaint(painter: _DashPainter()),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = InkPalette.rule
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + dash, 0.5), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Press feedback: a small spring scale, no ripple. Reduced motion
/// removes the scale; the tap still registers instantly.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final String? semanticLabel;

  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.reduceMotion = false,
    this.semanticLabel,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scale = (_down && !widget.reduceMotion) ? 0.97 : 1.0;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _down = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _down = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: scale,
          duration: widget.reduceMotion ? Duration.zero : Motion.fast,
          curve: Motion.snap,
          child: widget.child,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool reduceMotion;
  final bool busy;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.reduceMotion = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;
    return Pressable(
      onTap: enabled ? onTap : null,
      reduceMotion: reduceMotion,
      semanticLabel: label,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
        decoration: BoxDecoration(
          color: enabled ? InkPalette.white : InkPalette.panelHi,
          border: Border.all(color: enabled ? InkPalette.white : InkPalette.rule),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy) ...[
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: InkPalette.black,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                style: TypeScale.label.copyWith(
                  color: enabled ? InkPalette.black : InkPalette.dim,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool reduceMotion;

  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.reduceMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      reduceMotion: reduceMotion,
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: InkPalette.panel,
          border: Border.all(color: InkPalette.rule),
        ),
        child: Text(
          label.toUpperCase(),
          style: TypeScale.label.copyWith(color: InkPalette.soft, fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Label/value row that cannot wrap its value: the label flexes and
/// ellipsizes, the value stays on one line. (The native Profile
/// count-wrapping bug, designed out.)
class StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const StatRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = InkPalette.white,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TypeScale.body.copyWith(color: InkPalette.mid),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TypeScale.body.copyWith(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            softWrap: false,
          ),
        ],
      ),
    );
  }
}

/// Fade-and-rise entrance with sibling stagger. Reduced motion:
/// content appears immediately, no travel, no delay.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final bool reduceMotion;

  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.reduceMotion = false,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _rise;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Motion.slow);
    final curved = CurvedAnimation(parent: _controller, curve: Motion.decode);
    _fade = curved;
    _rise = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curved);
    if (widget.reduceMotion) {
      _controller.value = 1;
    } else {
      final delay = Motion.staggerDelay(widget.index);
      if (delay == Duration.zero) {
        _controller.forward();
      } else {
        Future.delayed(delay, () {
          if (mounted) _controller.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion) return widget.child;
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _rise, child: widget.child),
    );
  }
}

/// CRT scanline overlay, matching the native aesthetic. Purely
/// decorative and pointer-transparent; toggled from Settings.
class ScanlinesOverlay extends StatelessWidget {
  final bool enabled;
  const ScanlinesOverlay({super.key, required this.enabled});

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return const Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(painter: _ScanlinePainter()),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = InkPalette.scan
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter old) => false;
}

/// Screen scaffold: black ground, safe padding, scanlines on top.
class AgentScaffold extends StatelessWidget {
  final Widget child;
  final bool scanlines;
  final Widget? bottomBar;

  const AgentScaffold({
    super.key,
    required this.child,
    this.scanlines = true,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: InkPalette.black,
      body: Stack(
        children: [
          SafeArea(child: child),
          ScanlinesOverlay(enabled: scanlines),
        ],
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Page header with optional back affordance. The back arrow and
/// system back run the same flat-stack action.
class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final VoidCallback? onBack;
  final bool reduceMotion;

  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.onBack,
    this.reduceMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null) ...[
            Pressable(
              onTap: onBack,
              reduceMotion: reduceMotion,
              semanticLabel: 'Back',
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: InkPalette.panel,
                  border: Border.all(color: InkPalette.rule),
                ),
                alignment: Alignment.center,
                child: const Text(
                  '←',
                  style: TextStyle(
                    fontFamily: TypeScale.family,
                    fontSize: 17,
                    color: InkPalette.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(eyebrow),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TypeScale.headline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
