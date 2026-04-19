import '../utils/constants.dart';

class DifficultySystem {
  double scrollSpeed(int score) {
    return (GameConstants.initialScrollSpeed + score * 2.8)
        .clamp(GameConstants.initialScrollSpeed, GameConstants.maxScrollSpeed);
  }

  double snakeProbability(int score) {
    return (score * 0.008).clamp(0.0, GameConstants.maxSnakeProbability);
  }

  Duration spawnInterval(int score) {
    final ms = (GameConstants.initialSpawnIntervalMs - score * 10)
        .clamp(GameConstants.minSpawnIntervalMs, GameConstants.initialSpawnIntervalMs);
    return Duration(milliseconds: ms);
  }
}
