import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import 'game_core.dart';

final class PocketDungeonGame extends FlameGame {
  PocketDungeonGame({required this.state, required this.playerColor});

  final GameState state;
  final ui.Color playerColor;
  final ValueNotifier<int> stateVersion = ValueNotifier(0);

  double _accumulator = 0;
  double _uiClock = 0;
  double _moveX = 0;
  double _moveY = 0;
  bool _attackRequested = false;
  bool _dodgeRequested = false;

  bool get isActive =>
      state.status == RunStatus.playing && !state.isAwaitingUpgrade;

  void setMovement(double x, double y) {
    _moveX = x;
    _moveY = y;
  }

  void pressAttack() {
    if (isActive) _attackRequested = true;
  }

  void pressDodge() {
    if (isActive) _dodgeRequested = true;
  }

  void pause() => pauseEngine();

  void resume() => resumeEngine();

  @override
  void update(double dt) {
    super.update(dt);
    if (!isActive) return;
    _accumulator += dt.clamp(0, 0.1).toDouble();
    const fixedStep = 1 / 60;
    var steps = 0;
    while (_accumulator >= fixedStep && steps < 6) {
      GameCore.step(
        state,
        fixedStep,
        GameInput(
          moveX: _moveX,
          moveY: _moveY,
          attackPressed: _attackRequested,
          dodgePressed: _dodgeRequested,
        ),
      );
      _attackRequested = false;
      _dodgeRequested = false;
      _accumulator -= fixedStep;
      steps++;
    }
    if (steps == 6) _accumulator = 0;
    if (!isActive) stateVersion.value++;
    _uiClock += dt;
    if (_uiClock >= 0.1) {
      _uiClock = 0;
      stateVersion.value++;
    }
  }

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    final screenWidth = size.x;
    final screenHeight = size.y;
    if (screenWidth <= 0 || screenHeight <= 0) return;

    canvas.drawColor(const ui.Color(0xFF0D1116), ui.BlendMode.src);
    final scale = math
        .min(
          screenWidth / GameCore.arenaWidth,
          screenHeight / GameCore.arenaHeight,
        )
        .toDouble();
    final offsetX = (screenWidth - GameCore.arenaWidth * scale) / 2;
    final offsetY = (screenHeight - GameCore.arenaHeight * scale) / 2;
    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale);
    _drawArena(canvas);
    canvas.restore();
  }

  void _drawArena(ui.Canvas canvas) {
    final arena = ui.Rect.fromLTWH(
      10,
      86,
      GameCore.arenaWidth - 20,
      GameCore.arenaHeight - 190,
    );
    final arenaPaint = ui.Paint()..color = const ui.Color(0xFF171D24);
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(arena, const ui.Radius.circular(28)),
      arenaPaint,
    );
    final borderPaint = ui.Paint()
      ..color = const ui.Color(0xFF313B44)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(arena, const ui.Radius.circular(28)),
      borderPaint,
    );

    final tilePaint = ui.Paint()
      ..color = const ui.Color(0x142E3B46)
      ..strokeWidth = 1;
    for (var x = 44.0; x < GameCore.arenaWidth - 20; x += 38) {
      canvas.drawLine(ui.Offset(x, 90), ui.Offset(x, 758), tilePaint);
    }
    for (var y = 124.0; y < 760; y += 38) {
      canvas.drawLine(ui.Offset(12, y), ui.Offset(418, y), tilePaint);
    }

    for (final enemy in state.enemies) {
      _drawEnemy(canvas, enemy);
    }
    _drawPlayer(canvas);
  }

  void _drawPlayer(ui.Canvas canvas) {
    final player = state.player;
    if (player.invulnerableRemaining > 0 &&
        (player.invulnerableRemaining * 18).floor().isEven) {
      return;
    }
    canvas.drawCircle(
      ui.Offset(player.x, player.y),
      GameCore.playerRadius + 7,
      ui.Paint()..color = playerColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      ui.Offset(player.x, player.y),
      GameCore.playerRadius,
      ui.Paint()..color = playerColor,
    );
    canvas.drawCircle(
      ui.Offset(player.x + player.facingX * 8, player.y + player.facingY * 8),
      4,
      ui.Paint()..color = const ui.Color(0xFF10151A),
    );
  }

  void _drawEnemy(ui.Canvas canvas, EnemyState enemy) {
    if (enemy.telegraphRemaining > 0) {
      final ratio =
          1 - enemy.telegraphRemaining / GameCore.enemyTelegraphDuration;
      final warning = ui.Paint()
        ..color = const ui.Color(0x55FF5E5E)
        ..style = ui.PaintingStyle.fill;
      canvas.drawCircle(
        ui.Offset(enemy.targetX, enemy.targetY),
        enemy.attackRadius * (0.72 + ratio * 0.28),
        warning,
      );
      final outline = ui.Paint()
        ..color = const ui.Color(0xFFFF7770)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(
        ui.Offset(enemy.targetX, enemy.targetY),
        enemy.attackRadius,
        outline,
      );
    }

    final color = switch (enemy.kind) {
      EnemyKind.chaser => const ui.Color(0xFFFF9075),
      EnemyKind.ranged => const ui.Color(0xFFC391FF),
      EnemyKind.charger => const ui.Color(0xFFFFD166),
      EnemyKind.boss => const ui.Color(0xFFFF5267),
    };
    final radius = enemy.kind == EnemyKind.boss ? 31.0 : GameCore.enemyRadius;
    canvas.drawCircle(
      ui.Offset(enemy.x, enemy.y),
      radius,
      ui.Paint()..color = color.withValues(alpha: 0.2),
    );
    canvas.drawCircle(
      ui.Offset(enemy.x, enemy.y),
      radius - 4,
      ui.Paint()..color = color,
    );

    final bar = ui.Rect.fromLTWH(
      enemy.x - radius,
      enemy.y - radius - 10,
      radius * 2,
      4,
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(bar, const ui.Radius.circular(2)),
      ui.Paint()..color = const ui.Color(0xFF414B54),
    );
    final health = ui.Rect.fromLTWH(
      bar.left,
      bar.top,
      bar.width * (enemy.health / enemy.maxHealth).clamp(0, 1).toDouble(),
      bar.height,
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(health, const ui.Radius.circular(2)),
      ui.Paint()..color = const ui.Color(0xFF74D99F),
    );
  }
}
