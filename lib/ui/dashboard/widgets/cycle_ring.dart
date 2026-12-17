import "dart:math";

import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

class RingSegment {
  const RingSegment({
    required this.startDay,
    required this.endDay,
    required this.color,
  });

  final int startDay;
  final int endDay;
  final Color color;
}

class CycleRing extends StatefulWidget {
  const CycleRing({
    super.key,
    required this.cycleLength,
    required this.selectedDay,
    required this.segments,
    required this.markerColor,
    required this.fillColor,
    this.onDaySelected,
    this.onDragEnd,
    this.size = 280,
    this.strokeWidth = 18,
    this.child,
  });

  final int cycleLength;
  final int? selectedDay; // null = no marker, dragging disabled
  final List<RingSegment> segments;
  final Color markerColor;
  final Color fillColor;
  final ValueChanged<int>? onDaySelected;
  final VoidCallback? onDragEnd;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  State<CycleRing> createState() => _CycleRingState();
}

class _CycleRingState extends State<CycleRing> {
  bool _dragging = false;

  Offset get _center => Offset(widget.size / 2, widget.size / 2);
  double get _radius => widget.size / 2 - widget.strokeWidth;
  double get _perDay => 2 * pi / widget.cycleLength;

  Offset _markerPosition(int day) {
    final angle = -pi / 2 + (day - 0.5) * _perDay;
    return _center + Offset(cos(angle), sin(angle)) * _radius;
  }

  int _dayAt(Offset position) {
    final d = position - _center;
    var angle = atan2(d.dy, d.dx) + pi / 2;
    if (angle < 0) angle += 2 * pi;
    final index = (angle / _perDay).floor().clamp(0, widget.cycleLength - 1);
    return index + 1;
  }

  void _onPanStart(DragStartDetails details) {
    final day = widget.selectedDay;
    if (day == null) return;
    // Only start dragging when the touch is close to the marker.
    final distance = (details.localPosition - _markerPosition(day)).distance;
    _dragging = distance <= widget.strokeWidth * 1.8;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final day = _dayAt(details.localPosition);
    if (day != widget.selectedDay) {
      HapticFeedback.selectionClick();
      widget.onDaySelected?.call(day);
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragging) widget.onDragEnd?.call();
    _dragging = false;
  }

  void _onPanCancel() {
    if (_dragging) widget.onDragEnd?.call();
    _dragging = false;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        onPanCancel: _onPanCancel,
        child: CustomPaint(
          painter: _CycleRingPainter(
            cycleLength: widget.cycleLength,
            markerDay: widget.selectedDay,
            segments: widget.segments,
            markerColor: widget.markerColor,
            fillColor: widget.fillColor,
            trackColor: Colors.grey.shade200,
            strokeWidth: widget.strokeWidth,
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

class _CycleRingPainter extends CustomPainter {
  _CycleRingPainter({
    required this.cycleLength,
    required this.markerDay,
    required this.segments,
    required this.markerColor,
    required this.fillColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final int cycleLength;
  final int? markerDay;
  final List<RingSegment> segments;
  final Color markerColor;
  final Color fillColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final perDay = 2 * pi / cycleLength;
    const top = -pi / 2;

    canvas.drawCircle(
      center,
      radius - strokeWidth / 2 - 8,
      Paint()..color = fillColor,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final capAngle = (strokeWidth / 2) / radius;
    const gap = 0.05;
    for (final segment in segments) {
      final start = top + (segment.startDay - 1) * perDay + capAngle + gap;
      final sweep =
          (segment.endDay - segment.startDay + 1) * perDay -
          2 * (capAngle + gap);
      if (sweep <= 0) continue;

      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = segment.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }

    final markerDay = this.markerDay;
    if (markerDay == null) return;

    // Marker sits in the middle of its day's slice.
    final angle = top + (markerDay - 0.5) * perDay;
    final position = center + Offset(cos(angle), sin(angle)) * radius;
    canvas.drawCircle(
      position,
      strokeWidth * 0.75,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      position,
      strokeWidth * 0.75,
      Paint()
        ..color = markerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      position,
      strokeWidth * 0.3,
      Paint()..color = markerColor,
    );
  }

  @override
  bool shouldRepaint(_CycleRingPainter old) =>
      old.markerDay != markerDay ||
      old.cycleLength != cycleLength ||
      old.segments != segments;
}
