import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'monkey_arm.dart';
import '../utils/constants.dart';

class MonkeyBody extends PositionComponent {
  late final MonkeyArm leftArm;
  late final MonkeyArm rightArm;

  // Shoulder offset from body center
  final Vector2 _leftShoulderOffset = Vector2(-18, -8);
  final Vector2 _rightShoulderOffset = Vector2(18, -8);

  static final _bodyPaint = Paint()..color = const Color(0xFF6D4C41);
  static final _facePaint = Paint()..color = const Color(0xFFBCAAA4);
  static final _eyePaint = Paint()..color = const Color(0xFF1A237E);

  MonkeyBody({required Vector2 position})
      : super(
          position: position,
          size: Vector2(GameConstants.monkeyBodyWidth, GameConstants.monkeyBodyHeight),
          anchor: Anchor.center,
        ) {
    leftArm = MonkeyArm(side: ArmSide.left);
    rightArm = MonkeyArm(side: ArmSide.right);
  }

  @override
  Future<void> onLoad() async {
    await addAll([leftArm, rightArm]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Update shoulder positions in screen space each frame
    leftArm.shoulder = absoluteCenter + _leftShoulderOffset;
    rightArm.shoulder = absoluteCenter + _rightShoulderOffset;
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Body (oval)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 6), width: 34, height: 40),
      _bodyPaint,
    );
    // Head
    canvas.drawCircle(Offset(cx, cy - 14), 18, _bodyPaint);
    // Face patch
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy - 12), width: 24, height: 20),
      _facePaint,
    );
    // Eyes
    canvas.drawCircle(Offset(cx - 6, cy - 16), 3.5, _eyePaint);
    canvas.drawCircle(Offset(cx + 6, cy - 16), 3.5, _eyePaint);
    // Ear nubs
    canvas.drawCircle(Offset(cx - 17, cy - 18), 5, _bodyPaint);
    canvas.drawCircle(Offset(cx + 17, cy - 18), 5, _bodyPaint);
  }

  Vector2 get leftShoulderWorld => absoluteCenter + _leftShoulderOffset;
  Vector2 get rightShoulderWorld => absoluteCenter + _rightShoulderOffset;
}
