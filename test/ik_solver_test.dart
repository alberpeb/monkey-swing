import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monkey_swing/systems/ik_solver.dart';

void main() {
  group('IKSolver', () {
    const upperLen = 45.0;
    const forearmLen = 40.0;

    test('elbow on fully extended arm points straight toward target', () {
      final shoulder = Vector2(0, 0);
      final target = Vector2(85, 0); // exactly upperLen + forearmLen
      final elbow = IKSolver.solveElbow(
        shoulder: shoulder,
        target: target,
        upperLen: upperLen,
        forearmLen: forearmLen,
        elbowSign: 1,
      );
      // Elbow should be at distance upperLen from shoulder toward target
      expect((elbow - shoulder).length, closeTo(upperLen, 0.5));
    });

    test('hand reaches exactly to target within arm reach', () {
      final shoulder = Vector2(100, 100);
      final target = Vector2(160, 150);
      final elbow = IKSolver.solveElbow(
        shoulder: shoulder,
        target: target,
        upperLen: upperLen,
        forearmLen: forearmLen,
        elbowSign: 1,
      );
      // Upper arm length check
      expect((elbow - shoulder).length, closeTo(upperLen, 1.0));
      // Forearm length check: elbow → target
      expect((target - elbow).length, closeTo(forearmLen, 1.0));
    });

    test('elbow bends opposite direction with negative sign', () {
      final shoulder = Vector2(0, 0);
      final target = Vector2(60, 0);
      final elbowPos = IKSolver.solveElbow(
        shoulder: shoulder,
        target: target,
        upperLen: upperLen,
        forearmLen: forearmLen,
        elbowSign: 1,
      );
      final elbowNeg = IKSolver.solveElbow(
        shoulder: shoulder,
        target: target,
        upperLen: upperLen,
        forearmLen: forearmLen,
        elbowSign: -1,
      );
      // Y components should be mirrored
      expect(elbowPos.y, closeTo(-elbowNeg.y, 1.0));
    });

    test('does not crash when target equals shoulder', () {
      final shoulder = Vector2(50, 50);
      expect(
        () => IKSolver.solveElbow(
          shoulder: shoulder,
          target: shoulder,
          upperLen: upperLen,
          forearmLen: forearmLen,
          elbowSign: 1,
        ),
        returnsNormally,
      );
    });

    test('clamps when target is farther than total arm length', () {
      final shoulder = Vector2(0, 0);
      final target = Vector2(200, 0); // way beyond max reach
      final elbow = IKSolver.solveElbow(
        shoulder: shoulder,
        target: target,
        upperLen: upperLen,
        forearmLen: forearmLen,
        elbowSign: 1,
      );
      expect((elbow - shoulder).length, lessThanOrEqualTo(upperLen + 1));
    });
  });
}
