import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum ObstacleType { branch, snake }

enum ObstacleSide { left, right }

class Obstacle extends PositionComponent {
  final ObstacleType type;
  final ObstacleSide side;
  double worldY;
  bool grabbed = false;

  static final _branchPaint = Paint()..color = const Color(0xFF5D4037);
  static final _snakePaint = Paint()..color = const Color(0xFF2E7D32);
  static final _snakeDetailPaint = Paint()
    ..color = const Color(0xFF1B5E20)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  Obstacle({
    required this.type,
    required this.side,
    required this.worldY,
    required double screenX,
  }) : super(
          size: Vector2(GameConstants.obstacleWidth, GameConstants.obstacleHeight),
          anchor: Anchor.center,
          position: Vector2(screenX, 0),
        );

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));

    if (type == ObstacleType.branch) {
      canvas.drawRRect(rrect, _branchPaint);
      // Wood grain lines
      final grainPaint = Paint()
        ..color = const Color(0xFF4E342E)
        ..strokeWidth = 1.5;
      for (double x = 12; x < size.x - 8; x += 14) {
        canvas.drawLine(Offset(x, 4), Offset(x + 6, size.y - 4), grainPaint);
      }
    } else {
      // Snake body
      canvas.drawRRect(rrect, _snakePaint);
      // Scale pattern
      for (double x = 8; x < size.x - 8; x += 16) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, size.y / 2), width: 14, height: 10),
          0,
          3.14,
          false,
          _snakeDetailPaint,
        );
      }
      // Snake head indicator (small triangle at one end)
      final headPaint = Paint()..color = const Color(0xFFFF6F00);
      final path = Path()
        ..moveTo(size.x - 4, size.y / 2)
        ..lineTo(size.x + 6, size.y / 2 - 5)
        ..lineTo(size.x + 6, size.y / 2 + 5)
        ..close();
      canvas.drawPath(path, headPaint);
    }
  }

  Vector2 get grabPoint => Vector2(position.x, position.y);
}
