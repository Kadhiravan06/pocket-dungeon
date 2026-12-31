import 'package:material_ui/material_ui.dart';

import '../game/game_core.dart';
import '../game/player_profile.dart';

final class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    required this.state,
    required this.profile,
    required this.onUpgrade,
    required this.onPlayAgain,
    required this.onHome,
    super.key,
  });

  final GameState state;
  final PlayerProfile profile;
  final Future<void> Function(PlayerProfile) onUpgrade;
  final VoidCallback onPlayAgain;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final won = state.status == RunStatus.won;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    won ? Icons.military_tech_rounded : Icons.nightlight_round,
                    size: 66,
                    color: won
                        ? const Color(0xFFFFB45E)
                        : const Color(0xFF91A0AB),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    won ? 'DUNGEON CLEARED' : 'RUN ENDED',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${state.mode == RunMode.quick ? 'Quick' : 'Normal'} run · '
                    '${(state.elapsedSeconds / 60).floor()}m '
                    '${(state.elapsedSeconds % 60).floor()}s',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFAAB5BE)),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171D24),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF303A43)),
                    ),
                    child: Column(
                      children: [
                        _ResultLine(
                          label: 'PERMANENT EMBERS',
                          value: '+${state.emberReward}',
                          color: const Color(0xFFFFB45E),
                        ),
                        const Divider(height: 24, color: Color(0xFF303A43)),
                        _ResultLine(
                          label: 'TOTAL EMBERS',
                          value: '${profile.embers}',
                          color: const Color(0xFF76E0B3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _RewardShop(
                    state: state,
                    profile: profile,
                    onUpgrade: onUpgrade,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: onPlayAgain,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      backgroundColor: const Color(0xFF76E0B3),
                      foregroundColor: const Color(0xFF102018),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    child: const Text('RUN IT BACK'),
                  ),
                  TextButton(
                    onPressed: onHome,
                    child: const Text('BACK TO CAMP'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _RewardShop extends StatelessWidget {
  const _RewardShop({
    required this.state,
    required this.profile,
    required this.onUpgrade,
  });

  final GameState state;
  final PlayerProfile profile;
  final Future<void> Function(PlayerProfile) onUpgrade;

  @override
  Widget build(BuildContext context) {
    if (state.emberReward == 0) {
      return const Text(
        'Clear a run to earn permanent Embers for upgrades and cosmetics.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF8F9BA5), fontSize: 12),
      );
    }

    final canHealth =
        profile.healthRank < PlayerProfile.maxUpgradeRank &&
        profile.embers >= profile.healthUpgradeCost;
    final canDamage =
        profile.damageRank < PlayerProfile.maxUpgradeRank &&
        profile.embers >= profile.damageUpgradeCost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SPEND EMBERS',
          style: TextStyle(
            color: Color(0xFF88959F),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        if (canHealth)
          _RewardUpgradeButton(
            title: 'Vitality · +10 max HP',
            cost: profile.healthUpgradeCost,
            onPressed: () {
              final updated = profile.buyHealthUpgrade();
              if (updated != null) onUpgrade(updated);
            },
          ),
        if (canDamage)
          _RewardUpgradeButton(
            title: 'Power · +5% attack',
            cost: profile.damageUpgradeCost,
            onPressed: () {
              final updated = profile.buyDamageUpgrade();
              if (updated != null) onUpgrade(updated);
            },
          ),
        if (!canHealth && !canDamage)
          const Text(
            'Save Embers for your next upgrade or a cosmetic dye.',
            style: TextStyle(color: Color(0xFF8F9BA5), fontSize: 12),
          ),
      ],
    );
  }
}

final class _RewardUpgradeButton extends StatelessWidget {
  const _RewardUpgradeButton({
    required this.title,
    required this.cost,
    required this.onPressed,
  });

  final String title;
  final int cost;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: const Color(0xFFDCE4EA),
          side: const BorderSide(color: Color(0xFF46535D)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text(title)),
            Text(
              '$cost Ember',
              style: const TextStyle(
                color: Color(0xFFFFB45E),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9EAAB4),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
