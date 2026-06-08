import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class Joystick extends StatefulWidget {
  final Function(double dx, double dy) onMove;
  final double size;
  final double maxSpeed;
  final double deadZone;

  const Joystick({
    super.key,
    required this.onMove,
    this.size = 160,
    this.maxSpeed = 3,
    this.deadZone = 0.08,
  });

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  Offset _knobPosition = Offset.zero;
  bool _isDragging = false;
  Timer? _holdTimer;
  double _lastDx = 0;
  double _lastDy = 0;

  double get _knobSize => (widget.size * 0.34).clamp(48.0, 60.0).toDouble();

  void _emitMove() {
    if (_isDragging) {
      widget.onMove(_lastDx, _lastDy);
    }
  }

  void _updatePosition(Offset localPosition) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final delta = localPosition - center;
    final distance = delta.distance;
    final maxDistance = widget.size / 2 - _knobSize / 2;

    if (distance > maxDistance) {
      final angle = atan2(delta.dy, delta.dx);
      _knobPosition = Offset(
        cos(angle) * maxDistance,
        sin(angle) * maxDistance,
      );
    } else {
      _knobPosition = delta;
    }

    final normalizedX = _knobPosition.dx / maxDistance;
    final normalizedY = _knobPosition.dy / maxDistance;

    final magnitude = sqrt(
      normalizedX * normalizedX + normalizedY * normalizedY,
    );
    if (magnitude < widget.deadZone) {
      _lastDx = 0;
      _lastDy = 0;
    } else {
      _lastDx = normalizedX * widget.maxSpeed;
      _lastDy = normalizedY * widget.maxSpeed;
    }

    widget.onMove(_lastDx, _lastDy);
    setState(() {});
  }

  void _resetPosition() {
    _holdTimer?.cancel();
    _holdTimer = null;
    _lastDx = 0;
    _lastDy = 0;
    setState(() {
      _knobPosition = Offset.zero;
      _isDragging = false;
    });
    widget.onMove(0, 0);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        setState(() => _isDragging = true);
        _updatePosition(details.localPosition);
        _holdTimer?.cancel();
        _holdTimer = Timer.periodic(
          const Duration(milliseconds: 16),
          (_) => _emitMove(),
        );
      },
      onPanUpdate: (details) {
        _updatePosition(details.localPosition);
      },
      onPanEnd: (_) => _resetPosition(),
      onPanCancel: () => _resetPosition(),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedSlide(
              offset: Offset(
                _knobPosition.dx / widget.size,
                _knobPosition.dy / widget.size,
              ),
              duration: _isDragging
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              child: Container(
                width: _knobSize,
                height: _knobSize,
                decoration: BoxDecoration(
                  color: _isDragging
                      ? Theme.of(context).colorScheme.primary
                      : Colors.white.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
