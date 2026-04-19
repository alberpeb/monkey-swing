import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class ScrollingBackground extends Component {
  final Vector2 gameSize;
  double _offset = 0;
  double scrollSpeed = 130;

  static final _bgPaint = Paint()..color = const Color(0xFF1A2F1A);
  static final _dotPaint = Paint()
    ..color = const Color(0xFF2D4A2D)
    ..style = PaintingStyle.fill;

  // Pre-computed dot positions for a tile
  static const double _tileH = 120;
  static const List<Offset> _dots = [
    Offset(30, 20), Offset(80, 55), Offset(140, 10), Offset(200, 70),
    Offset(50, 90), Offset(170, 40), Offset(100, 100), Offset(240, 25),
    Offset(10, 60), Offset(220, 95),
  ];

  ScrollingBackground({required this.gameSize});

  @override
  void update(double dt) {
    _offset = (_offset + scrollSpeed * dt) % _tileH;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, gameSize.x, gameSize.y),
      _bgPaint,
    );
    // Scrolling dot texture to convey motion
    for (double y = -_tileH + _offset; y < gameSize.y + _tileH; y += _tileH) {
      for (final dot in _dots) {
        if (dot.dx < gameSize.x) {
          canvas.drawCircle(Offset(dot.dx, y + dot.dy), 2.5, _dotPaint);
        }
      }
    }
  }
}
