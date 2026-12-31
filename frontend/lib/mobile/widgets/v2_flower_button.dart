// SPDX-FileCopyrightText: 2026 luminescq
// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../service/connect.dart';
import 'v2_tokens.dart';

class V2FlowerButton extends StatefulWidget {
  const V2FlowerButton({
    super.key,
    required this.state,
    required this.onTap,
    this.size = V2Sizes.connectButton,
    this.enabled = true,
  });

  final ConnectState state;
  final VoidCallback onTap;
  final double size;
  final bool enabled;

  @override
  State<V2FlowerButton> createState() => _V2FlowerButtonState();
}

class _V2FlowerButtonState extends State<V2FlowerButton>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // 90 deg/s = 4000ms per full revolution.
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    // 3.2s breathing period (1.6s half-cycle).
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant V2FlowerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    switch (widget.state) {
      case ConnectState.connecting:
      case ConnectState.disconnecting:
        _pulseController.stop();
        _pulseController.value = 0;
        if (!_spinController.isAnimating) {
          _spinController.repeat();
        }
      case ConnectState.connected:
        _spinController.stop();
        if (!_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        }
      case ConnectState.disconnected:
        _spinController.stop();
        _pulseController.stop();
        _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = V2ThemeScope.of(context);
    final size = widget.size;
    final connected = widget.state == ConnectState.connected;
    final busy =
        widget.state == ConnectState.connecting ||
        widget.state == ConnectState.disconnecting;
    final ringColor = c.flower;

    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Кольцо (+ бегущая дуга при подключении).
              AnimatedBuilder(
                animation: Listenable.merge([
                  _spinController,
                  _pulseController,
                ]),
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.square(size),
                    painter: _RingPainter(
                      color: ringColor,
                      arcColor: busy ? Colors.white : null,
                    ),
                  ),
                ),
                builder: (context, child) {
                  final scale = connected ? _pulseAnimation.value : 1.0;
                  final angle = _spinController.value * 2 * math.pi;
                  return Transform.scale(
                    scale: scale,
                    child: Transform.rotate(angle: angle, child: child),
                  );
                },
              ),
              // Буква «S» в центре.
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = connected ? _pulseAnimation.value : 1.0;
                  return Transform.scale(scale: scale, child: child);
                },
                child: Text(
                  'S',
                  style: TextStyle(
                    fontFamily: V2Fonts.display,
                    fontSize: size * 0.52,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: ringColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.color, this.arcColor});

  final Color color;
  final Color? arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.05;
    final radius = size.width / 2 - stroke / 2 - size.width * 0.02;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );

    if (arcColor != null) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi / 2,
        false,
        Paint()
          ..color = arcColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.arcColor != arcColor;
}
