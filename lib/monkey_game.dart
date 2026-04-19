import 'package:flame/game.dart';
import 'components/monkey_body.dart';
import 'components/obstacle.dart';
import 'components/scrolling_bg.dart';
import 'systems/difficulty.dart';
import 'systems/spawner.dart';
import 'utils/constants.dart';

enum GameState { menu, playing, dead }

class MonkeyGame extends FlameGame {
  GameState state = GameState.menu;
  int score = 0;
  int bestScore = 0;

  final _difficulty = DifficultySystem();
  late MonkeyBody _monkey;
  late ScrollingBackground _bg;
  late Spawner _spawner;

  final List<Obstacle> _obstacles = [];
  double _worldOffset = 0;
  double _monkeyWorldY = 0;
  bool _isHanging = true;

  void Function(int score)? onDeath;
  void Function(int score)? onScoreUpdate;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _bg = ScrollingBackground(gameSize: size);
    add(_bg);

    _monkey = MonkeyBody(
      position: Vector2(size.x / 2, size.y * GameConstants.monkeyScreenY),
    );
    add(_monkey);

    _spawner = Spawner(
      difficulty: _difficulty,
      getWorldOffset: () => _worldOffset,
      screenWidth: size.x,
      screenHeight: size.y,
      onSpawn: _addObstacle,
    );
  }

  void startGame() {
    state = GameState.playing;
    score = 0;
    _worldOffset = 0;
    _monkeyWorldY = 0;
    _isHanging = true;
    _obstacles.clear();
    for (final obs in List.of(_obstacles)) {
      obs.removeFromParent();
    }
  }

  void commandGrab(ObstacleSide side) {
    if (state != GameState.playing) return;

    final windowTop = size.y * GameConstants.grabWindowTop;
    final windowBottom = size.y * GameConstants.grabWindowBottom;

    // Find nearest obstacle on this side within grab window
    Obstacle? best;
    double bestDist = double.infinity;

    for (final obs in _obstacles) {
      if (obs.grabbed || obs.side != side) continue;
      final screenY = obs.worldY - _worldOffset + size.y * GameConstants.monkeyScreenY;
      if (screenY >= windowTop && screenY <= windowBottom) {
        final dist = (screenY - size.y * GameConstants.grabWindowTop).abs();
        if (dist < bestDist) {
          bestDist = dist;
          best = obs;
        }
      }
    }

    if (best == null) {
      // Miss: start falling
      if (_isHanging) {
        _isHanging = false;
        final arm = side == ObstacleSide.left ? _monkey.leftArm : _monkey.rightArm;
        arm.relax();
      }
      return;
    }

    best.grabbed = true;

    // Move monkey to this branch's worldY
    _monkeyWorldY = best.worldY;

    // Trigger IK reach
    final obstacleScreenPos = Vector2(
      best.position.x,
      size.y * GameConstants.monkeyScreenY + (best.worldY - _monkeyWorldY),
    );
    final arm = side == ObstacleSide.left ? _monkey.leftArm : _monkey.rightArm;
    arm.reachToward(obstacleScreenPos);

    // Relax other arm
    final otherArm = side == ObstacleSide.left ? _monkey.rightArm : _monkey.leftArm;
    otherArm.relax();

    _isHanging = true;
    score++;
    _spawner.updateScore(score);
    onScoreUpdate?.call(score);
    if (score > bestScore) bestScore = score;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state != GameState.playing) return;

    final speed = _difficulty.scrollSpeed(score);
    _bg.scrollSpeed = speed;
    _worldOffset += speed * dt;

    // Update obstacle screen positions
    final toRemove = <Obstacle>[];
    for (final obs in _obstacles) {
      obs.position.y = (obs.worldY - _worldOffset) + size.y * GameConstants.monkeyScreenY;
      // Remove obstacles that have scrolled well past the bottom
      if (obs.position.y > size.y + 60) {
        toRemove.add(obs);
      }
    }
    for (final obs in toRemove) {
      _obstacles.remove(obs);
      obs.removeFromParent();
    }

    // If monkey is not hanging, it falls (worldY stays, offset increases)
    if (!_isHanging) {
      final monkeyScreenY = (_monkeyWorldY - _worldOffset) + size.y * GameConstants.monkeyScreenY;
      if (monkeyScreenY > size.y + 40) {
        _triggerDeath();
        return;
      }
    }

    _spawner.update(dt);
  }

  void _addObstacle(Obstacle obs) {
    _obstacles.add(obs);
    add(obs);
  }

  void _triggerDeath() {
    state = GameState.dead;
    onDeath?.call(score);
  }
}
