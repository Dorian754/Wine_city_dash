import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/wine_dash_game.dart';

void main() {
  final game = WineDashGame();
  runApp(GameWidget(game: game));
}