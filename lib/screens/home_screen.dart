import 'package:material_ui/material_ui.dart';

import '../game/game_core.dart';
import '../game/player_profile.dart';

final class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.profile,
    required this.onStart,
    required this.onProfileChanged,
    super.key,
  });

  final PlayerProfile profile;
  final ValueChanged<RunMode> onStart;
  final Future<void> Function(PlayerProfile) onProfileChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Icon(
                    Icons.shield_moon_rounded,
                    color: Color(0xFF76E0B3),
                    size: 56,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'POCKET DUNGEON',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'One more run. One more ember.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFAAB5BE)),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: _cardDecoration(),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: Color(0xFFFFB45E),
                          size: 30,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'YOUR EMBERS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: Color(0xFFBBC5CD),
                            ),
                          ),
                        ),
                        Text(
                          '${profile.embers}',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const _SectionLabel('CHOOSE YOUR RUN'),
                  const SizedBox(height: 10),
                  _ModeCard(
                    title: 'QUICK',
                    duration: '~2 min',
                    description:
                        'Two encounters. One boss. Perfect for a break.',
                    reward: '+1 Ember on clear',
                    icon: Icons.bolt_rounded,
                    onTap: () => onStart(RunMode.quick),
                  ),
                  const SizedBox(height: 10),
                  _ModeCard(
                    title: 'NORMAL',
                    duration: '~10 min',
                    description:
                        'Three floors, more threats, a tougher finale.',
                    reward: '+5 Embers on clear',
                    icon: Icons.explore_rounded,
                    onTap: () => onStart(RunMode.normal),
                  ),
                  const SizedBox(height: 22),
                  const _SectionLabel('BETWEEN-RUN UPGRADES'),
                  const SizedBox(height: 10),
                  _UpgradeShop(profile: profile, onChanged: onProfileChanged),
                  const SizedBox(height: 16),
                  const Text(
                    'Offline single-player. Permanent upgrades are capped; '
                    'cosmetics never change combat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF77838D),
                      fontSize: 11,
                      height: 1.4,
                    ),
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

final class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.duration,
    required this.description,
    required this.reward,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String duration;
  final String description;
  final String reward;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF171D24),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF26352F),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: const Color(0xFF76E0B3)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          duration,
                          style: const TextStyle(
                            color: Color(0xFFABB7C0),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFFBAC4CC),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      reward,
                      style: const TextStyle(
                        color: Color(0xFFFFB45E),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Color(0xFF76E0B3)),
            ],
          ),
        ),
      ),
    );
  }
}

final class _UpgradeShop extends StatelessWidget {
  const _UpgradeShop({required this.profile, required this.onChanged});

  final PlayerProfile profile;
  final Future<void> Function(PlayerProfile) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _ShopRow(
            title: 'Vitality',
            detail: '+10 max health · Rank ${profile.healthRank}/2',
            cost: profile.healthUpgradeCost,
            owned: profile.healthRank >= PlayerProfile.maxUpgradeRank,
            canBuy: profile.embers >= profile.healthUpgradeCost,
            onBuy: () {
              final updated = profile.buyHealthUpgrade();
              if (updated != null) onChanged(updated);
            },
          ),
          const Divider(height: 1, color: Color(0xFF303A43)),
          _ShopRow(
            title: 'Power',
            detail: '+5% attack damage · Rank ${profile.damageRank}/2',
            cost: profile.damageUpgradeCost,
            owned: profile.damageRank >= PlayerProfile.maxUpgradeRank,
            canBuy: profile.embers >= profile.damageUpgradeCost,
            onBuy: () {
              final updated = profile.buyDamageUpgrade();
              if (updated != null) onChanged(updated);
            },
          ),
          const Divider(height: 1, color: Color(0xFF303A43)),
          _CosmeticRow(
            name: 'Frost',
            color: const Color(0xFF91D8FF),
            cost: 4,
            profile: profile,
            onChanged: onChanged,
          ),
          const Divider(height: 1, color: Color(0xFF303A43)),
          _CosmeticRow(
            name: 'Violet',
            color: const Color(0xFFC391FF),
            cost: 6,
            profile: profile,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

final class _ShopRow extends StatelessWidget {
  const _ShopRow({
    required this.title,
    required this.detail,
    required this.cost,
    required this.owned,
    required this.canBuy,
    required this.onBuy,
  });

  final String title;
  final String detail;
  final int cost;
  final bool owned;
  final bool canBuy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF9EAAB4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (owned)
            const Text(
              'MAX',
              style: TextStyle(
                color: Color(0xFF76E0B3),
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            )
          else
            _BuyButton(cost: cost, canBuy: canBuy, onPressed: onBuy),
        ],
      ),
    );
  }
}

final class _CosmeticRow extends StatelessWidget {
  const _CosmeticRow({
    required this.name,
    required this.color,
    required this.cost,
    required this.profile,
    required this.onChanged,
  });

  final String name;
  final Color color;
  final int cost;
  final PlayerProfile profile;
  final Future<void> Function(PlayerProfile) onChanged;

  @override
  Widget build(BuildContext context) {
    final id = name.toLowerCase();
    final unlocked = profile.unlockedCosmetics.contains(id);
    final selected = profile.selectedCosmetic == id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.circle, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$name dye',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (selected)
            const Text(
              'EQUIPPED',
              style: TextStyle(
                color: Color(0xFF76E0B3),
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            )
          else if (unlocked)
            TextButton(
              onPressed: () => onChanged(profile.selectCosmetic(id)),
              child: const Text('EQUIP'),
            )
          else
            _BuyButton(
              cost: cost,
              canBuy: profile.embers >= cost,
              onPressed: () {
                final updated = profile.buyCosmetic(id, cost);
                if (updated != null) onChanged(updated);
              },
            ),
        ],
      ),
    );
  }
}

final class _BuyButton extends StatelessWidget {
  const _BuyButton({
    required this.cost,
    required this.canBuy,
    required this.onPressed,
  });

  final int cost;
  final bool canBuy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: canBuy ? onPressed : null,
      style: FilledButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: const Color(0xFF29352F),
        foregroundColor: const Color(0xFF9BEAC6),
      ),
      child: Text('$cost EMBER'),
    );
  }
}

final class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF88959F),
      fontSize: 11,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.5,
    ),
  );
}

BoxDecoration _cardDecoration() => BoxDecoration(
  color: const Color(0xFF171D24),
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xFF303A43)),
);
