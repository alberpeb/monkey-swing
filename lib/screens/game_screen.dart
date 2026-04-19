import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../monkey_game.dart';
import '../components/obstacle.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final MonkeyGame _game;
  int _score = 0;
  bool _dead = false;

  @override
  void initState() {
    super.initState();
    _game = MonkeyGame();
    _game.onScoreUpdate = (s) => setState(() => _score = s);
    _game.onDeath = (s) => setState(() => _dead = true);
  }

  @override
  void dispose() {
    _game.onDeath = null;
    _game.onScoreUpdate = null;
    super.dispose();
  }

  void _restart() {
    setState(() {
      _dead = false;
      _score = 0;
    });
    _game.startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Flame game canvas
            GameWidget(game: _game),

            // Tap zones — left and right halves
            if (!_dead)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTapDown: (_) {
                        if (_game.state == GameState.menu) {
                          _game.startGame();
                        }
                        _game.commandGrab(ObstacleSide.left);
                      },
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTapDown: (_) {
                        if (_game.state == GameState.menu) {
                          _game.startGame();
                        }
                        _game.commandGrab(ObstacleSide.right);
                      },
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                ],
              ),

            // Score HUD
            if (_game.state == GameState.playing)
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    '$_score',
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                ),
              ),

            // "Tap to start" prompt
            if (_game.state == GameState.menu)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'MONKEY\nSWING',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 4,
                        shadows: [Shadow(color: Colors.black, blurRadius: 12)],
                      ),
                    ),
                    SizedBox(height: 32),
                    Text(
                      'TAP LEFT OR RIGHT\nTO GRAB BRANCHES',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 48),
                    Text(
                      '▼  TAP TO START  ▼',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

            // Game over overlay
            if (_dead)
              GameOverOverlay(
                score: _score,
                bestScore: _game.bestScore,
                onRestart: _restart,
              ),
          ],
        ),
      ),
    );
  }
}
