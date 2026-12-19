import 'package:flutter/material.dart';

/// Isometric package symbol for the merchant surplus destination.
class MerchantSurplusIcon extends StatelessWidget {
  /// Uses outlined faces when inactive and toned faces when selected.
  const new({required this.selected, super.key});

  /// Whether this destination is selected.
  final bool selected;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: _MerchantSurplusIconPainter(
      color:
          IconTheme.of(context).color ?? Theme.of(context).colorScheme.primary,
      selected: selected,
    ),
  );
}

class _MerchantSurplusIconPainter extends CustomPainter {
  const new({required this.color, required this.selected});

  final Color color;
  final bool selected;

  static const _topShade = 0.3;
  static const _sideShade = 0.68;
  static const _top = Offset(12, 2.75);
  static const _left = Offset(3, 7.5);
  static const _right = Offset(21, 7.5);
  static const _middle = Offset(12, 12.25);
  static const _lowerLeft = Offset(3, 16.75);
  static const _lowerRight = Offset(21, 16.75);
  static const _bottom = Offset(12, 21.5);

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    final silhouette = Path()
      ..addPolygon([
        _top,
        _right,
        _lowerRight,
        _bottom,
        _lowerLeft,
        _left,
      ], true);
    final joins = Path()
      ..moveTo(_left.dx, _left.dy)
      ..lineTo(_middle.dx, _middle.dy)
      ..lineTo(_right.dx, _right.dy)
      ..moveTo(_middle.dx, _middle.dy)
      ..lineTo(_bottom.dx, _bottom.dy);
    if (selected) {
      canvas
        ..drawPath(
          Path()..addPolygon([_top, _right, _middle, _left], true),
          Paint()..color = color.withValues(alpha: _topShade),
        )
        ..drawPath(
          Path()..addPolygon([_right, _lowerRight, _bottom, _middle], true),
          Paint()..color = color.withValues(alpha: _sideShade),
        );
    }
    canvas
      ..drawPath(silhouette, outline)
      ..drawPath(joins, outline);
  }

  @override
  bool shouldRepaint(_MerchantSurplusIconPainter oldDelegate) =>
      color != oldDelegate.color || selected != oldDelegate.selected;
}
