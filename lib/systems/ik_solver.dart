import 'dart:math' as math;
import 'package:flame/components.dart';

class IKSolver {
  /// Analytic 2-bone IK. Returns elbow position given shoulder, target, and bone lengths.
  /// [elbowSign]: +1 bends elbow "outward" (right arm), -1 bends "inward" (left arm).
  static Vector2 solveElbow({
    required Vector2 shoulder,
    required Vector2 target,
    required double upperLen,
    required double forearmLen,
    required int elbowSign,
  }) {
    final diff = target - shoulder;
    final d = diff.length.clamp(0.001, upperLen + forearmLen - 0.001);
    final dir = diff.normalized();

    final cosA = ((d * d) + (upperLen * upperLen) - (forearmLen * forearmLen)) /
        (2.0 * d * upperLen);
    final a = math.acos(cosA.clamp(-1.0, 1.0));

    // Perpendicular rotated 90° from the shoulder→target direction
    final perp = Vector2(-dir.y, dir.x) * elbowSign.toDouble();

    return shoulder +
        (dir * upperLen * math.cos(a)) +
        (perp * upperLen * math.sin(a));
  }
}
