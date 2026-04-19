import 'dart:math';
import '../components/obstacle.dart';
import 'difficulty.dart';

class Spawner {
  final DifficultySystem difficulty;
  final double Function() getWorldOffset;
  final double screenWidth;
  final double screenHeight;
  final void Function(Obstacle) onSpawn;

  final _random = Random();
  double _timer = 0;
  int _score = 0;

  // X centers for left/right obstacles
  late final double _leftX;
  late final double _rightX;

  Spawner({
    required this.difficulty,
    required this.getWorldOffset,
    required this.screenWidth,
    required this.screenHeight,
    required this.onSpawn,
  }) {
    _leftX = screenWidth * 0.25;
    _rightX = screenWidth * 0.75;
  }

  void updateScore(int score) => _score = score;

  void update(double dt) {
    _timer += dt;
    final intervalSec = difficulty.spawnInterval(_score).inMilliseconds / 1000.0;
    if (_timer >= intervalSec) {
      _timer = 0;
      _spawnPair();
    }
  }

  void _spawnPair() {
    final spawnWorldY = getWorldOffset() - screenHeight * 0.12;
    final snakeProb = difficulty.snakeProbability(_score);

    // Decide which side gets the snake (or neither)
    ObstacleType leftType = ObstacleType.branch;
    ObstacleType rightType = ObstacleType.branch;

    if (_random.nextDouble() < snakeProb) {
      // Put snake on a random side
      if (_random.nextBool()) {
        leftType = ObstacleType.snake;
      } else {
        rightType = ObstacleType.snake;
      }
    }

    final leftObstacle = Obstacle(
      type: leftType,
      side: ObstacleSide.left,
      worldY: spawnWorldY,
      screenX: _leftX,
    );
    final rightObstacle = Obstacle(
      type: rightType,
      side: ObstacleSide.right,
      worldY: spawnWorldY,
      screenX: _rightX,
    );

    onSpawn(leftObstacle);
    onSpawn(rightObstacle);
  }
}
