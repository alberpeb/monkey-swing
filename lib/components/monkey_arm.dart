import 'dart:ui';
import 'package:flame/components.dart';
import '../systems/ik_solver.dart';
import '../utils/constants.dart';

enum ArmSide { left, right }

class MonkeyArm extends Component {
  final ArmSide side;

  // World-space shoulder anchor (set by MonkeyBody each frame)
  Vector2 shoulder = Vector2.zero();

  // Current hand position (animated toward target)
  Vector2 _hand = Vector2.zero();
  Vector2 _targetHand = Vector2.zero();

  // Resting hand offset from shoulder (relaxed pose)
  late Vector2 _restOffset;

  double _tweenProgress = 1.0;
  Vector2 _tweenStart = Vector2.zero();

  static final _armPaint = Paint()
    ..color = const Color(0xFFA1887F)
    ..strokeWidth = 9
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final _jointPaint = Paint()..color = const Color(0xFF8D6E63);

  MonkeyArm({required this.side}) {
    _restOffset = side == ArmSide.left
        ? Vector2(-25, 30)
        : Vector2(25, 30);
  }

  void reachToward(Vector2 target) {
    _tweenStart = Vector2.copy(_hand);
    _targetHand = Vector2.copy(target);
    _tweenProgress = 0.0;
  }

  void relax() {
    _targetHand = shoulder + _restOffset;
    _tweenStart = Vector2.copy(_hand);
    _tweenProgress = 0.0;
  }

  @override
  void update(double dt) {
    if (_tweenProgress < 1.0) {
      _tweenProgress = (_tweenProgress + dt / GameConstants.armTweenDuration).clamp(0.0, 1.0);
      final t = _easeOut(_tweenProgress);
      _hand = _tweenStart + (_targetHand - _tweenStart) * t;
    }
  }

  @override
  void render(Canvas canvas) {
    final elbow = IKSolver.solveElbow(
      shoulder: shoulder,
      target: _hand,
      upperLen: GameConstants.upperArmLength,
      forearmLen: GameConstants.forearmLength,
      elbowSign: side == ArmSide.left ? -1 : 1,
    );

    // Upper arm: shoulder → elbow
    canvas.drawLine(
      Offset(shoulder.x, shoulder.y),
      Offset(elbow.x, elbow.y),
      _armPaint,
    );
    // Forearm: elbow → hand
    canvas.drawLine(
      Offset(elbow.x, elbow.y),
      Offset(_hand.x, _hand.y),
      _armPaint,
    );
    // Elbow joint circle
    canvas.drawCircle(Offset(elbow.x, elbow.y), 5.5, _jointPaint);
  }

  double _easeOut(double t) => 1.0 - (1.0 - t) * (1.0 - t);
}
