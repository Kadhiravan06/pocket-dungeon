import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

final class PlayerProfile {
  const PlayerProfile({
    this.embers = 0,
    this.healthRank = 0,
    this.damageRank = 0,
    this.unlockedCosmetics = const {'ember'},
    this.selectedCosmetic = 'ember',
  });

  static const int maxUpgradeRank = 2;
  static const String _cosmeticPreference = 'pocket_dungeon_profile_v1';

  final int embers;
  final int healthRank;
  final int damageRank;
  final Set<String> unlockedCosmetics;
  final String selectedCosmetic;

  int get healthUpgradeCost =>
      healthRank >= maxUpgradeRank ? 0 : 3 + healthRank * 2;
  int get damageUpgradeCost =>
      damageRank >= maxUpgradeRank ? 0 : 4 + damageRank * 3;

  PlayerProfile addEmbers(int amount) {
    if (amount <= 0) return this;
    return PlayerProfile(
      embers: embers + amount,
      healthRank: healthRank,
      damageRank: damageRank,
      unlockedCosmetics: unlockedCosmetics,
      selectedCosmetic: selectedCosmetic,
    );
  }

  PlayerProfile? buyHealthUpgrade() {
    if (healthRank >= maxUpgradeRank || embers < healthUpgradeCost) return null;
    return PlayerProfile(
      embers: embers - healthUpgradeCost,
      healthRank: healthRank + 1,
      damageRank: damageRank,
      unlockedCosmetics: unlockedCosmetics,
      selectedCosmetic: selectedCosmetic,
    );
  }

  PlayerProfile? buyDamageUpgrade() {
    if (damageRank >= maxUpgradeRank || embers < damageUpgradeCost) return null;
    return PlayerProfile(
      embers: embers - damageUpgradeCost,
      healthRank: healthRank,
      damageRank: damageRank + 1,
      unlockedCosmetics: unlockedCosmetics,
      selectedCosmetic: selectedCosmetic,
    );
  }

  PlayerProfile? buyCosmetic(String cosmetic, int cost) {
    if (unlockedCosmetics.contains(cosmetic) || embers < cost) return null;
    return PlayerProfile(
      embers: embers - cost,
      healthRank: healthRank,
      damageRank: damageRank,
      unlockedCosmetics: {...unlockedCosmetics, cosmetic},
      selectedCosmetic: cosmetic,
    );
  }

  PlayerProfile selectCosmetic(String cosmetic) {
    if (!unlockedCosmetics.contains(cosmetic)) return this;
    return PlayerProfile(
      embers: embers,
      healthRank: healthRank,
      damageRank: damageRank,
      unlockedCosmetics: unlockedCosmetics,
      selectedCosmetic: cosmetic,
    );
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'embers': embers,
    'healthRank': healthRank,
    'damageRank': damageRank,
    'unlockedCosmetics': unlockedCosmetics.toList()..sort(),
    'selectedCosmetic': selectedCosmetic,
  };

  factory PlayerProfile.fromJson(Map<String, Object?> json) {
    if (json['version'] != 1) {
      throw const FormatException('Unsupported profile version.');
    }
    final storedUnlocks = json['unlockedCosmetics'];
    if (storedUnlocks != null &&
        (storedUnlocks is! List ||
            storedUnlocks.any((value) => value is! String))) {
      throw const FormatException('Profile cosmetics must be a list of IDs.');
    }
    final selectedValue = json['selectedCosmetic'];
    if (selectedValue != null && selectedValue is! String) {
      throw const FormatException('Selected cosmetic must be an ID.');
    }
    final unlocked =
        (storedUnlocks as List<Object?>? ?? const []).cast<String>().toSet()
          ..add('ember');
    final selected = selectedValue as String? ?? 'ember';
    return PlayerProfile(
      embers: _readInt(json, 'embers', min: 0, max: 1000000),
      healthRank: _readInt(json, 'healthRank', min: 0, max: maxUpgradeRank),
      damageRank: _readInt(json, 'damageRank', min: 0, max: maxUpgradeRank),
      unlockedCosmetics: unlocked,
      selectedCosmetic: unlocked.contains(selected) ? selected : 'ember',
    );
  }

  static int _readInt(
    Map<String, Object?> json,
    String key, {
    required int min,
    required int max,
  }) {
    final value = json[key];
    if (value == null) return 0;
    if (value is! num || !value.isFinite) {
      throw FormatException('Profile field "$key" must be a finite number.');
    }
    return value.toInt().clamp(min, max).toInt();
  }
}

final class ProfileRepository {
  const ProfileRepository();

  Future<PlayerProfile> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(PlayerProfile._cosmeticPreference);
    if (encoded == null) return const PlayerProfile();
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved profile must be a JSON object.');
    }
    return PlayerProfile.fromJson(decoded);
  }

  Future<void> save(PlayerProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      PlayerProfile._cosmeticPreference,
      jsonEncode(profile.toJson()),
    );
  }
}
