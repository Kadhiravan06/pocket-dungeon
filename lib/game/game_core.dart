import 'dart:math' as math;

enum RunMode { quick, normal }

enum RunStatus { playing, won, lost }

enum EnemyKind { chaser, ranged, charger, boss }

enum RunUpgrade { mend, power, quickstep }

final class GameInput {
  const GameInput({
    this.moveX = 0,
    this.moveY = 0,
    this.attackPressed = false,
    this.dodgePressed = false,
  });

  final double moveX;
  final double moveY;
  final bool attackPressed;
  final bool dodgePressed;
}

final class ProfileBonuses {
  const ProfileBonuses({this.healthRank = 0, this.damageRank = 0});

  final int healthRank;
  final int damageRank;
}

final class PlayerState {
  PlayerState({
    required this.x,
    required this.y,
    required this.maxHealth,
    required this.health,
    required this.damage,
  });

  double x;
  double y;
  double maxHealth;
  double health;
  double damage;
  double facingX = 0;
  double facingY = -1;
  double attackCooldown = 0;
  double dodgeCooldown = 0;
  double dodgeRemaining = 0;
  double invulnerableRemaining = 0;
  double dodgeX = 0;
  double dodgeY = -1;
  double dodgeCooldownMultiplier = 1;
  double damageMultiplier = 1;
}

final class EnemyState {
  EnemyState({
    required this.id,
    required this.kind,
    required this.x,
    required this.y,
    required this.health,
    required this.maxHealth,
    required this.speed,
    required this.damage,
    required this.attackRange,
    required this.attackRadius,
    required this.attackInterval,
  });

  final int id;
  final EnemyKind kind;
  double x;
  double y;
  double health;
  final double maxHealth;
  final double speed;
  final double damage;
  final double attackRange;
  final double attackRadius;
  final double attackInterval;
  double attackCooldown = 0.6;
  double telegraphRemaining = 0;
  double targetX = 0;
  double targetY = 0;
}

final class GameState {
  GameState({
    required this.mode,
    required this.seed,
    required this.randomState,
    required this.player,
    required this.enemies,
    required this.combatRoomCount,
  });

  final RunMode mode;
  final int seed;
  int randomState;
  final PlayerState player;
  final List<EnemyState> enemies;
  final int combatRoomCount;
  final List<RunUpgrade> acquiredUpgrades = [];
  RunStatus status = RunStatus.playing;
  int completedCombatRooms = 0;
  int roomNumber = 1;
  int nextEnemyId = 0;
  List<RunUpgrade>? pendingUpgradeChoices;
  double elapsedSeconds = 0;

  bool get isBossRoom => completedCombatRooms >= combatRoomCount;

  bool get isAwaitingUpgrade => pendingUpgradeChoices != null;

  int get emberReward {
    if (status != RunStatus.won) return 0;
    return mode == RunMode.quick ? 1 : 5;
  }
}

final class GameCore {
  static const double arenaWidth = 430;
  static const double arenaHeight = 860;
  static const double playerRadius = 17;
  static const double enemyRadius = 18;
  static const double playerSpeed = 190;
  static const double attackRange = 112;
  static const double dodgeDuration = 0.23;
  static const double invulnerabilityDuration = 0.38;
  static const double enemyTelegraphDuration = 0.65;
  static const List<List<EnemyKind>> _encounterTemplates = [
    [EnemyKind.chaser, EnemyKind.chaser, EnemyKind.charger, EnemyKind.ranged],
    [EnemyKind.chaser, EnemyKind.ranged, EnemyKind.chaser, EnemyKind.ranged],
    [EnemyKind.charger, EnemyKind.chaser, EnemyKind.ranged, EnemyKind.chaser],
    [EnemyKind.ranged, EnemyKind.charger, EnemyKind.charger, EnemyKind.chaser],
  ];

  static GameState start(
    RunMode mode,
    int seed, {
    ProfileBonuses bonuses = const ProfileBonuses(),
  }) {
    final healthRank = bonuses.healthRank.clamp(0, 2).toInt();
    final damageRank = bonuses.damageRank.clamp(0, 2).toInt();
    final player = PlayerState(
      x: arenaWidth / 2,
      y: arenaHeight / 2,
      maxHealth: 100.0 + healthRank * 10,
      health: 100.0 + healthRank * 10,
      damage: 28 * (1 + damageRank * 0.05),
    );
    final state = GameState(
      mode: mode,
      seed: seed,
      randomState: seed == 0 ? 0x6d2b79f5 : seed,
      player: player,
      enemies: [],
      combatRoomCount: mode == RunMode.quick ? 2 : 6,
    );
    _loadRoom(state);
    return state;
  }

  static void step(GameState state, double dt, GameInput input) {
    if (state.status != RunStatus.playing || state.isAwaitingUpgrade) return;
    final elapsed = dt.clamp(0, 0.05).toDouble();
    if (elapsed == 0) return;
    state.elapsedSeconds += elapsed;

    final player = state.player;
    player.attackCooldown = math
        .max(0.0, player.attackCooldown - elapsed)
        .toDouble();
    player.dodgeCooldown = math
        .max(0.0, player.dodgeCooldown - elapsed)
        .toDouble();
    player.dodgeRemaining = math
        .max(0.0, player.dodgeRemaining - elapsed)
        .toDouble();
    player.invulnerableRemaining = math
        .max(0.0, player.invulnerableRemaining - elapsed)
        .toDouble();

    var moveX = input.moveX;
    var moveY = input.moveY;
    final moveLength = math.sqrt(moveX * moveX + moveY * moveY);
    if (moveLength > 1) {
      moveX /= moveLength;
      moveY /= moveLength;
    }
    if (moveX.abs() + moveY.abs() > 0.01) {
      player.facingX = moveX;
      player.facingY = moveY;
    }

    if (input.dodgePressed && player.dodgeCooldown <= 0) {
      if (moveX.abs() + moveY.abs() <= 0.01) {
        moveX = player.facingX;
        moveY = player.facingY;
      }
      final length = math.sqrt(moveX * moveX + moveY * moveY);
      if (length > 0) {
        player.dodgeX = moveX / length;
        player.dodgeY = moveY / length;
      }
      player.dodgeRemaining = dodgeDuration;
      player.invulnerableRemaining = invulnerabilityDuration;
      player.dodgeCooldown = 1.15 * player.dodgeCooldownMultiplier;
    }

    final speed = player.dodgeRemaining > 0 ? playerSpeed * 2 : playerSpeed;
    player.x += moveX * speed * elapsed;
    player.y += moveY * speed * elapsed;
    if (player.dodgeRemaining > 0 && moveX.abs() + moveY.abs() <= 0.01) {
      player.x += player.dodgeX * playerSpeed * 2 * elapsed;
      player.y += player.dodgeY * playerSpeed * 2 * elapsed;
    }
    player.x = player.x
        .clamp(playerRadius, arenaWidth - playerRadius)
        .toDouble();
    player.y = player.y.clamp(110, arenaHeight - 140).toDouble();

    if (input.attackPressed && player.attackCooldown <= 0) {
      _attack(state);
      player.attackCooldown = 0.34;
    }

    for (final enemy in state.enemies) {
      if (enemy.health <= 0) continue;
      _updateEnemy(state, enemy, elapsed);
      if (state.status == RunStatus.lost) break;
    }
    state.enemies.removeWhere((enemy) => enemy.health <= 0);
    if (state.status != RunStatus.playing || state.enemies.isNotEmpty) return;

    if (state.isBossRoom) {
      state.status = RunStatus.won;
      return;
    }

    state.completedCombatRooms++;
    if (state.completedCombatRooms % 2 == 0) {
      state.pendingUpgradeChoices = _chooseUpgrades(state);
    } else {
      _loadRoom(state);
    }
  }

  static void chooseUpgrade(GameState state, RunUpgrade upgrade) {
    final choices = state.pendingUpgradeChoices;
    if (state.status != RunStatus.playing ||
        choices == null ||
        !choices.contains(upgrade)) {
      return;
    }
    state.acquiredUpgrades.add(upgrade);
    switch (upgrade) {
      case RunUpgrade.mend:
        state.player.health = math
            .min(state.player.maxHealth, state.player.health + 35)
            .toDouble();
        break;
      case RunUpgrade.power:
        state.player.damageMultiplier += 0.18;
        break;
      case RunUpgrade.quickstep:
        state.player.dodgeCooldownMultiplier = math
            .max(0.55, state.player.dodgeCooldownMultiplier - 0.12)
            .toDouble();
        break;
    }
    state.pendingUpgradeChoices = null;
    _loadRoom(state);
  }

  static List<RunUpgrade> _chooseUpgrades(GameState state) {
    final upgrades = List<RunUpgrade>.of(RunUpgrade.values);
    final first = _nextInt(state, upgrades.length);
    final firstUpgrade = upgrades.removeAt(first);
    final second = upgrades[_nextInt(state, upgrades.length)];
    return [firstUpgrade, second];
  }

  static void _attack(GameState state) {
    EnemyState? target;
    var closest = attackRange;
    for (final enemy in state.enemies) {
      final distance = _distance(
        state.player.x,
        state.player.y,
        enemy.x,
        enemy.y,
      );
      if (distance < closest) {
        closest = distance;
        target = enemy;
      }
    }
    if (target != null) {
      target.health -= state.player.damage * state.player.damageMultiplier;
    }
  }

  static void _updateEnemy(GameState state, EnemyState enemy, double dt) {
    final player = state.player;
    enemy.attackCooldown = math.max(0.0, enemy.attackCooldown - dt).toDouble();
    if (enemy.telegraphRemaining > 0) {
      enemy.telegraphRemaining = math.max(0, enemy.telegraphRemaining - dt);
      if (enemy.telegraphRemaining == 0) {
        if (player.invulnerableRemaining <= 0 &&
            _distance(player.x, player.y, enemy.targetX, enemy.targetY) <=
                enemy.attackRadius) {
          player.health -= enemy.damage;
          if (player.health <= 0) {
            player.health = 0;
            state.status = RunStatus.lost;
          }
        }
        enemy.attackCooldown = enemy.attackInterval;
      }
      return;
    }

    final dx = player.x - enemy.x;
    final dy = player.y - enemy.y;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance > enemy.attackRange * 0.72) {
      final speedMultiplier = enemy.kind == EnemyKind.charger ? 1.35 : 1;
      enemy.x += dx / distance * enemy.speed * speedMultiplier * dt;
      enemy.y += dy / distance * enemy.speed * speedMultiplier * dt;
    } else if (enemy.attackCooldown <= 0) {
      enemy.targetX = player.x;
      enemy.targetY = player.y;
      enemy.telegraphRemaining = enemyTelegraphDuration;
    }
  }

  static void _loadRoom(GameState state) {
    state.roomNumber = state.completedCombatRooms + 1;
    state.enemies.clear();
    final isBoss = state.isBossRoom;
    final counts = state.mode == RunMode.quick
        ? const [2, 3]
        : const [2, 3, 3, 4, 4, 4];
    final count = isBoss ? 1 : counts[state.completedCombatRooms];
    final template =
        _encounterTemplates[_nextInt(state, _encounterTemplates.length)];
    for (var index = 0; index < count; index++) {
      final kind = isBoss ? EnemyKind.boss : template[index % template.length];
      final angle =
          (math.pi * 2 * index / count) + (_nextInt(state, 1000) / 1000 * 0.6);
      final radius = isBoss ? 225.0 : 210.0 + _nextInt(state, 80);
      final x = (arenaWidth / 2 + math.cos(angle) * radius)
          .clamp(35, arenaWidth - 35)
          .toDouble();
      final y = (arenaHeight / 2 + math.sin(angle) * radius)
          .clamp(140, arenaHeight - 170)
          .toDouble();
      final floor = state.completedCombatRooms ~/ 2;
      final baseHealth = isBoss ? 260.0 : 48.0 + floor * 7;
      state.enemies.add(
        EnemyState(
          id: state.nextEnemyId++,
          kind: kind,
          x: x,
          y: y,
          health: baseHealth,
          maxHealth: baseHealth,
          speed: isBoss ? 60.0 : 54.0 + floor * 2,
          damage: isBoss ? 19 : 9 + floor.toDouble(),
          attackRange: switch (kind) {
            EnemyKind.chaser => 70,
            EnemyKind.ranged => 205,
            EnemyKind.charger => 265,
            EnemyKind.boss => 235,
          },
          attackRadius: switch (kind) {
            EnemyKind.chaser => 48,
            EnemyKind.ranged => 72,
            EnemyKind.charger => 60,
            EnemyKind.boss => 104,
          },
          attackInterval: switch (kind) {
            EnemyKind.chaser => 1.55,
            EnemyKind.ranged => 1.9,
            EnemyKind.charger => 2.1,
            EnemyKind.boss => 1.45,
          },
        ),
      );
    }
  }

  static int _nextInt(GameState state, int max) {
    var value = state.randomState;
    value ^= value << 13;
    value ^= value >> 17;
    value ^= value << 5;
    state.randomState = value & 0x7fffffff;
    return state.randomState % max;
  }

  static double _distance(double x1, double y1, double x2, double y2) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    return math.sqrt(dx * dx + dy * dy);
  }
}
