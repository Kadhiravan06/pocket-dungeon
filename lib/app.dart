import 'package:material_ui/material_ui.dart';

import 'game/game_core.dart';
import 'game/game_screen.dart';
import 'game/player_profile.dart';
import 'screens/home_screen.dart';
import 'screens/results_screen.dart';

final class PocketDungeonApp extends StatefulWidget {
  const PocketDungeonApp({super.key});

  @override
  State<PocketDungeonApp> createState() => _PocketDungeonAppState();
}

final class _PocketDungeonAppState extends State<PocketDungeonApp> {
  final ProfileRepository _repository = const ProfileRepository();
  PlayerProfile _profile = const PlayerProfile();
  RunMode? _activeMode;
  GameState? _finishedRun;
  bool _loading = true;
  String? _profileLoadError;
  int _seed = DateTime.now().microsecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _repository.load();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
        _profileLoadError = null;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _profileLoadError = error.message;
      });
    }
  }

  void _startRun(RunMode mode) {
    setState(() {
      _seed++;
      _finishedRun = null;
      _activeMode = mode;
    });
  }

  Future<void> _finishRun(GameState state) async {
    final reward = state.emberReward;
    final updated = _profile.addEmbers(reward);
    await _repository.save(updated);
    if (!mounted) return;
    setState(() {
      _profile = updated;
      _activeMode = null;
      _finishedRun = state;
    });
  }

  Future<void> _updateProfile(PlayerProfile profile) async {
    await _repository.save(profile);
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Dungeon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF76E0B3),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1116),
        useMaterial3: true,
      ),
      home: _loading
          ? const _LoadingScreen()
          : _profileLoadError != null
          ? _ProfileLoadErrorScreen(
              message: _profileLoadError!,
              onRetry: () {
                setState(() => _loading = true);
                _loadProfile();
              },
            )
          : _activeMode != null
          ? GameScreen(
              mode: _activeMode!,
              seed: _seed,
              profile: _profile,
              onFinished: _finishRun,
              onQuit: () => setState(() => _activeMode = null),
            )
          : _finishedRun != null
          ? ResultsScreen(
              state: _finishedRun!,
              profile: _profile,
              onUpgrade: _updateProfile,
              onPlayAgain: () => _startRun(_finishedRun!.mode),
              onHome: () => setState(() => _finishedRun = null),
            )
          : HomeScreen(
              profile: _profile,
              onStart: _startRun,
              onProfileChanged: _updateProfile,
            ),
    );
  }
}

final class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

final class _ProfileLoadErrorScreen extends StatelessWidget {
  const _ProfileLoadErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFFB45E),
                size: 44,
              ),
              const SizedBox(height: 12),
              const Text(
                'Saved profile could not be read',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFABB7C0)),
              ),
              const SizedBox(height: 18),
              FilledButton(onPressed: onRetry, child: const Text('RETRY')),
            ],
          ),
        ),
      ),
    );
  }
}
