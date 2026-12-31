import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import 'game_core.dart';
import 'player_profile.dart';
import 'pocket_dungeon_game.dart';

final class GameScreen extends StatefulWidget {
  const GameScreen({
    required this.mode,
    required this.seed,
    required this.profile,
    required this.onFinished,
    required this.onQuit,
    super.key,
  });

  final RunMode mode;
  final int seed;
  final PlayerProfile profile;
  final ValueChanged<GameState> onFinished;
  final VoidCallback onQuit;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

final class _GameScreenState extends State<GameScreen> {
  late final PocketDungeonGame _game;
  bool _paused = false;
  bool _resultSent = false;

  @override
  void initState() {
    super.initState();
    _game = PocketDungeonGame(
      state: GameCore.start(
        widget.mode,
        widget.seed,
        bonuses: ProfileBonuses(
          healthRank: widget.profile.healthRank,
          damageRank: widget.profile.damageRank,
        ),
      ),
      playerColor: _colorFor(widget.profile.selectedCosmetic),
    );
  }

  @override
  void dispose() {
    _game.stateVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            GameWidget(game: _game),
            ValueListenableBuilder<int>(
              valueListenable: _game.stateVersion,
              builder: (context, version, _) {
                final state = _game.state;
                if (!_resultSent &&
                    (state.status == RunStatus.won ||
                        state.status == RunStatus.lost)) {
                  _resultSent = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) widget.onFinished(state);
                  });
                }
                return _Hud(state: state, onPause: _togglePause);
              },
            ),
            if (!_paused && _game.isActive)
              Positioned(
                left: 18,
                bottom: 20,
                child: _JoystickPad(
                  onChanged: (movement) =>
                      _game.setMovement(movement.dx, movement.dy),
                ),
              ),
            if (!_paused && _game.isActive)
              Positioned(
                right: 20,
                bottom: 25,
                child: _ActionButtons(
                  onAttack: _game.pressAttack,
                  onDodge: _game.pressDodge,
                ),
              ),
            if (_game.state.isAwaitingUpgrade)
              _UpgradePicker(
                choices: _game.state.pendingUpgradeChoices!,
                onChoose: (upgrade) {
                  GameCore.chooseUpgrade(_game.state, upgrade);
                  _game.stateVersion.value++;
                  setState(() {});
                },
              ),
            if (_paused)
              _PauseOverlay(onResume: _togglePause, onQuit: widget.onQuit),
          ],
        ),
      ),
    );
  }

  void _togglePause() {
    if (_paused) {
      _game.resume();
    } else {
      _game.pause();
    }
    setState(() => _paused = !_paused);
  }
}

final class _Hud extends StatelessWidget {
  const _Hud({required this.state, required this.onPause});

  final GameState state;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final totalRooms = state.combatRoomCount + 1;
    return Positioned(
      top: 10,
      left: 18,
      right: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: _panelDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        state.mode == RunMode.quick
                            ? 'QUICK RUN'
                            : 'NORMAL RUN',
                        style: const TextStyle(
                          color: Color(0xFF76E0B3),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        state.isBossRoom
                            ? 'BOSS'
                            : 'ROOM ${state.roomNumber} / $totalRooms',
                        style: const TextStyle(
                          color: Color(0xFFB7C0C9),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: state.player.health / state.player.maxHealth,
                      backgroundColor: const Color(0xFF37424B),
                      color: state.player.health < 30
                          ? const Color(0xFFFF6B6B)
                          : const Color(0xFF76E0B3),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${state.player.health.ceil()} / ${state.player.maxHealth.ceil()} HP',
                    style: const TextStyle(
                      color: Color(0xFFD8E0E7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          _CircleButton(
            icon: Icons.pause_rounded,
            label: 'Pause run',
            onPressed: onPause,
          ),
        ],
      ),
    );
  }
}

final class _JoystickPad extends StatefulWidget {
  const _JoystickPad({required this.onChanged});

  final ValueChanged<Offset> onChanged;

  @override
  State<_JoystickPad> createState() => _JoystickPadState();
}

final class _JoystickPadState extends State<_JoystickPad> {
  Offset _direction = Offset.zero;

  void _update(Offset globalPosition) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) return;
    final local = renderObject.globalToLocal(globalPosition);
    final center = Offset(
      renderObject.size.width / 2,
      renderObject.size.height / 2,
    );
    final delta = local - center;
    const radius = 52.0;
    final length = delta.distance;
    final direction = length <= radius ? delta / radius : delta / length;
    setState(() => _direction = direction);
    widget.onChanged(direction);
  }

  void _release() {
    setState(() => _direction = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Movement joystick',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (details) => _update(details.globalPosition),
        onPanUpdate: (details) => _update(details.globalPosition),
        onPanEnd: (_) => _release(),
        onPanCancel: _release,
        child: SizedBox(
          width: 144,
          height: 144,
          child: CustomPaint(painter: _JoystickPainter(direction: _direction)),
        ),
      ),
    );
  }
}

final class _JoystickPainter extends CustomPainter {
  const _JoystickPainter({required this.direction});

  final Offset direction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 59, Paint()..color = const Color(0xBB151C22));
    canvas.drawCircle(
      center,
      59,
      Paint()
        ..color = const Color(0xFF53616B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      center + direction * 38,
      25,
      Paint()..color = const Color(0xFF9BAAB5),
    );
    canvas.drawCircle(
      center + direction * 38,
      25,
      Paint()
        ..color = const Color(0xFFE6EDF2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_JoystickPainter oldDelegate) =>
      oldDelegate.direction != direction;
}

final class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.onAttack, required this.onDodge});

  final VoidCallback onAttack;
  final VoidCallback onDodge;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _ActionButton(
          icon: Icons.bolt_rounded,
          label: 'DODGE',
          color: const Color(0xFF4C8EB8),
          size: 74,
          onPressed: onDodge,
        ),
        const SizedBox(width: 12),
        _ActionButton(
          icon: Icons.sports_martial_arts_rounded,
          label: 'ATTACK',
          color: const Color(0xFFD86C56),
          size: 94,
          onPressed: onAttack,
        ),
      ],
    );
  }
}

final class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.size,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTapDown: (_) => onPressed(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.9),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: size * 0.34, color: Colors.white),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _UpgradePicker extends StatelessWidget {
  const _UpgradePicker({required this.choices, required this.onChoose});

  final List<RunUpgrade> choices;
  final ValueChanged<RunUpgrade> onChoose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xCC080C10),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'FLOOR CLEARED',
                style: TextStyle(
                  color: Color(0xFF76E0B3),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose one upgrade',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              for (final upgrade in choices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _UpgradeCard(
                    upgrade: upgrade,
                    onTap: () => onChoose(upgrade),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _UpgradeCard extends StatelessWidget {
  const _UpgradeCard({required this.upgrade, required this.onTap});

  final RunUpgrade upgrade;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (title, description, icon) = switch (upgrade) {
      RunUpgrade.mend => (
        'Field dressing',
        'Restore up to 35 health.',
        Icons.health_and_safety_rounded,
      ),
      RunUpgrade.power => (
        'Heavy strike',
        'Deal 18% more attack damage.',
        Icons.flash_on_rounded,
      ),
      RunUpgrade.quickstep => (
        'Quickstep',
        'Recover from dodge 12% faster.',
        Icons.directions_run_rounded,
      ),
    };
    return Material(
      color: const Color(0xFF1A222A),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF76E0B3), size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFFB2BDC6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF87939D)),
            ],
          ),
        ),
      ),
    );
  }
}

final class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.onResume, required this.onQuit});

  final VoidCallback onResume;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xD9080C10),
      child: Center(
        child: Container(
          width: 290,
          padding: const EdgeInsets.all(24),
          decoration: _panelDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PAUSED',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onResume,
                style: _primaryButtonStyle(),
                child: const Text('RESUME RUN'),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: onQuit, child: const Text('LEAVE RUN')),
            ],
          ),
        ),
      ),
    );
  }
}

final class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: const Color(0xFF222B33),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, color: const Color(0xFFD4DDE4)),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _panelDecoration() => BoxDecoration(
  color: const Color(0xE8171D24),
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: const Color(0xFF343E47)),
);

ButtonStyle _primaryButtonStyle() => FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(52),
  backgroundColor: const Color(0xFF76E0B3),
  foregroundColor: const Color(0xFF102018),
  textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

Color _colorFor(String cosmetic) => switch (cosmetic) {
  'frost' => const Color(0xFF91D8FF),
  'violet' => const Color(0xFFC391FF),
  _ => const Color(0xFF76E0B3),
};
