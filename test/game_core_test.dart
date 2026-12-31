import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_dungeon/game/game_core.dart';
import 'package:pocket_dungeon/game/player_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GameCore', () {
    test('same seed creates the same first encounter', () {
      final first = GameCore.start(RunMode.quick, 41);
      final second = GameCore.start(RunMode.quick, 41);

      expect(
        first.enemies.map((enemy) => enemy.kind).toList(),
        second.enemies.map((enemy) => enemy.kind).toList(),
      );
      expect(
        first.enemies.map((enemy) => enemy.x).toList(),
        second.enemies.map((enemy) => enemy.x).toList(),
      );
      expect(first.randomState, second.randomState);
    });

    test('attack aim assist hits the nearest enemy in range', () {
      final state = GameCore.start(RunMode.quick, 8);
      final target = state.enemies.first;
      final other = state.enemies.last;
      target.x = state.player.x + 55;
      target.y = state.player.y;
      other.x = state.player.x + 105;
      other.y = state.player.y;
      final targetHealth = target.health;
      final otherHealth = other.health;

      GameCore.step(state, 0.016, const GameInput(attackPressed: true));

      expect(target.health, lessThan(targetHealth));
      expect(other.health, otherHealth);
    });

    test('dodge makes the player invulnerable through a telegraphed hit', () {
      final state = GameCore.start(RunMode.quick, 7);
      final enemy = state.enemies.first;
      enemy.x = state.player.x;
      enemy.y = state.player.y;
      enemy.targetX = state.player.x;
      enemy.targetY = state.player.y;
      enemy.telegraphRemaining = 0.01;
      final health = state.player.health;

      GameCore.step(state, 0.02, const GameInput(dodgePressed: true));

      expect(state.player.health, health);
      expect(state.player.invulnerableRemaining, greaterThan(0));
    });

    test('an unavoided telegraph can end a run without a payout', () {
      final state = GameCore.start(RunMode.quick, 18);
      final enemy = state.enemies.first;
      state.player.health = 1;
      enemy.targetX = state.player.x;
      enemy.targetY = state.player.y;
      enemy.telegraphRemaining = 0.001;

      GameCore.step(state, 0.01, const GameInput());

      expect(state.status, RunStatus.lost);
      expect(state.emberReward, 0);
    });

    test('successful Quick run pays one Ember; failure pays none', () {
      final state = GameCore.start(RunMode.quick, 11);
      _clearRoom(state);
      GameCore.step(state, 0.016, const GameInput());
      _clearRoom(state);
      GameCore.step(state, 0.016, const GameInput());

      final upgrade = state.pendingUpgradeChoices!.first;
      GameCore.chooseUpgrade(state, upgrade);
      expect(state.isBossRoom, isTrue);
      _clearRoom(state);
      GameCore.step(state, 0.016, const GameInput());

      expect(state.status, RunStatus.won);
      expect(state.emberReward, 1);

      final failed = GameCore.start(RunMode.normal, 12);
      failed.status = RunStatus.lost;
      expect(failed.emberReward, 0);
    });

    test('profile bonuses are capped at the planned ranks', () {
      final fresh = GameCore.start(RunMode.quick, 1);
      final upgraded = GameCore.start(
        RunMode.quick,
        1,
        bonuses: const ProfileBonuses(healthRank: 99, damageRank: 99),
      );

      expect(upgraded.player.maxHealth, fresh.player.maxHealth + 20);
      expect(upgraded.player.damage, closeTo(fresh.player.damage * 1.1, 0.001));
    });

    test('Normal mode runs through three temporary upgrades and a boss', () {
      final state = GameCore.start(RunMode.normal, 29);
      for (var room = 0; room < 6; room++) {
        _clearRoom(state);
        GameCore.step(state, 0.016, const GameInput());
        final choices = state.pendingUpgradeChoices;
        if (choices != null) {
          GameCore.chooseUpgrade(state, choices.first);
        }
      }

      expect(state.completedCombatRooms, 6);
      expect(state.isBossRoom, isTrue);
      expect(state.enemies.single.kind, EnemyKind.boss);
      _clearRoom(state);
      GameCore.step(state, 0.016, const GameInput());

      expect(state.status, RunStatus.won);
      expect(state.emberReward, 5);
      state.status = RunStatus.lost;
      expect(state.emberReward, 0);
    });
  });

  group('PlayerProfile', () {
    test(
      'purchases capped upgrades and cosmetics with persistent currency',
      () {
        final profile = const PlayerProfile(embers: 20);
        final healthUpgrade = profile.buyHealthUpgrade()!;
        final damageUpgrade = healthUpgrade.buyDamageUpgrade()!;
        final frostDye = damageUpgrade.buyCosmetic('frost', 4)!;

        expect(healthUpgrade.healthRank, 1);
        expect(damageUpgrade.damageRank, 1);
        expect(frostDye.unlockedCosmetics, contains('frost'));
        expect(frostDye.selectedCosmetic, 'frost');
        expect(frostDye.embers, 9);
        expect(
          PlayerProfile(
            embers: frostDye.embers,
            healthRank: 2,
            damageRank: frostDye.damageRank,
            unlockedCosmetics: frostDye.unlockedCosmetics,
            selectedCosmetic: frostDye.selectedCosmetic,
          ).buyHealthUpgrade(),
          isNull,
        );
      },
    );

    test(
      'versioned profile survives serialization and clamps invalid ranks',
      () {
        final decoded = PlayerProfile.fromJson({
          ...const PlayerProfile(embers: 7, healthRank: 1).toJson(),
          'damageRank': 99,
        });

        expect(decoded.embers, 7);
        expect(decoded.healthRank, 1);
        expect(decoded.damageRank, PlayerProfile.maxUpgradeRank);
        expect(decoded.selectedCosmetic, 'ember');
      },
    );

    test('malformed profile fields fail explicitly', () {
      expect(
        () => PlayerProfile.fromJson({
          ...const PlayerProfile().toJson(),
          'healthRank': 'not a rank',
        }),
        throwsFormatException,
      );
    });

    test('repository persists the local profile between loads', () async {
      SharedPreferences.setMockInitialValues({});
      const repository = ProfileRepository();
      const profile = PlayerProfile(
        embers: 6,
        healthRank: 1,
        unlockedCosmetics: {'ember', 'frost'},
        selectedCosmetic: 'frost',
      );

      await repository.save(profile);
      final restored = await repository.load();

      expect(restored.embers, profile.embers);
      expect(restored.healthRank, profile.healthRank);
      expect(restored.unlockedCosmetics, profile.unlockedCosmetics);
      expect(restored.selectedCosmetic, profile.selectedCosmetic);
    });
  });
}

void _clearRoom(GameState state) {
  for (final enemy in state.enemies) {
    enemy.health = 0;
  }
}
