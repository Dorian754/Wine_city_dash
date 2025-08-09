import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';

class WineDashGame extends FlameGame with TapDetector, HasCollisionDetection {
  late Player player;
  double speed = 220; // world speed (px/s)
  double spawnTimer = 0;
  final Random _rng = Random();
  int score = 0;
  bool isGameOver = false;

  @override
  Color backgroundColor() => const Color(0xFF101016);

  @override
  Future<void> onLoad() async {
    camera.viewport = FixedResolutionViewport(Vector2(800, 450));
    player = Player()..position = Vector2(120, size.y - 80);
    add(player);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver) return;

    spawnTimer += dt;
    if (spawnTimer > 1.2 + _rng.nextDouble()) {
      spawnTimer = 0;
      final box = Obstacle(speed: speed)
        ..position = Vector2(size.x + 40, size.y - 60);
      add(box);
      speed += 2; // slowly ramp difficulty
      score += 1;
    }
  }

  @override
  void onTap() {
    if (isGameOver) {
      // restart
      isGameOver = false;
      speed = 220;
      score = 0;
      children.whereType<Obstacle>().forEach(remove);
      player.reset();
      return;
    }
    player.jump();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // simple HUD
    const textStyle = TextStyle(color: Colors.white, fontSize: 18);
    final tp = TextPainter(
      text: TextSpan(text: 'Score: $score', style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(12, 10));

    if (isGameOver) {
      final over = TextPainter(
        text: const TextSpan(
            text: 'Game Over\nTap to restart',
            style: TextStyle(color: Colors.white, fontSize: 28)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.x);
      over.paint(canvas, Offset((size.x - over.width) / 2, size.y / 3));
    }
  }

  void gameOver() {
    isGameOver = true;
  }
}

class Player extends RectangleComponent with HasGameRef<WineDashGame> {
  double vy = 0;
  final double gravity = 900;
  final double jumpV = -420;
  final double groundY = 370;

  Player()
      : super(size: Vector2(40, 40), paint: Paint()..color = const Color(0xFFE84D7A));

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
    position = Vector2(120, groundY);
  }

  @override
  void update(double dt) {
    super.update(dt);
    vy += gravity * dt;
    y += vy * dt;
    if (y > groundY) {
      y = groundY;
      vy = 0;
    }
  }

  void jump() {
    if (y >= groundY - 0.5) {
      vy = jumpV;
    }
  }

  void reset() {
    position = Vector2(120, groundY);
    vy = 0;
  }
}

class Obstacle extends RectangleComponent with HasGameRef<WineDashGame> {
  final double speed;

  Obstacle({required this.speed})
      : super(size: Vector2(30, 60), paint: Paint()..color = const Color(0xFF46C2FF));

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
  }

  @override
  void update(double dt) {
    super.update(dt);
    x -= speed * dt;
    if (x < -50) removeFromParent();

    // simple AABB hit detection
    if (toRect().overlaps(gameRef.player.toRect())) {
      gameRef.gameOver();
    }
  }
}