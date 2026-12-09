import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:prove_it/core/data/round_deck.dart';
import 'package:prove_it/core/utils/round_id.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/games/bomb/data/bomb_category_bank.dart';
import 'package:prove_it/features/games/content_packs/friends_pack.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/party_round_layout.dart';
import 'package:prove_it/features/monetization/data/party_ads.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';

/// Runs "Wer hat die Bombe?": a hidden timer between 10 and 90 seconds.
class BombScreen extends StatefulWidget {
  const BombScreen({super.key, required this.players, required this.isGerman});

  final List<String> players;
  final bool isGerman;

  @override
  State<BombScreen> createState() => _BombScreenState();
}

class _BombScreenState extends State<BombScreen> {
  final _deck = RoundDeck(StorageKeys.usedBombCategories);
  final _random = Random();
  Timer? _timer;
  AudioPlayer? _audio;
  final _clock = Stopwatch();
  Duration _limit = Duration.zero;
  int _player = 0;
  BombCategory? _category;
  String _roundId = '';
  bool _loading = false;
  bool _failed = false;
  bool _finished = false;
  bool _confirmingRestart = false;

  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await PartyAds.showBetweenRounds();
      if (!mounted) return;
      final category = await _deck.draw(
        PartyStore.hasFriendsPack
            ? [...bombCategories, ...friendsCategories]
            : bombCategories,
        (entry) => entry.$1,
      );
      if (!mounted) return;
      _limit = Duration(seconds: 10 + _random.nextInt(81));
      setState(() {
        _player = _random.nextInt(widget.players.length);
        _category = category;
        _roundId = RoundId.generate();
        _finished = false;
        _failed = false;
      });
      _clock
        ..reset()
        ..start();
      _timer?.cancel();
      _timer = Timer(_limit, _finish);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _finish() {
    if (!mounted || _finished) return;
    _timer?.cancel();
    _clock.stop();
    setState(() {
      _finished = true;
    });
    PartyAds.completedRound();
    PartyAccount.record(
      _roundId,
      'bomb',
      widget.players,
      [
        for (final (index, name) in widget.players.indexed)
          if (index != _player) name,
      ],
      eliminated: [widget.players[_player]],
    );
    unawaited(HapticFeedback.heavyImpact());
    unawaited(_playExplosion());
  }

  /// The sound is optional: no audio error may escape and disturb the round.
  ///
  /// Leaving the screen while the sound is still being prepared disposes the
  /// player in [dispose]. `audioplayers` then reports "Stream closed before it
  /// got prepared" as a plain [Exception], so every error is caught here.
  Future<void> _playExplosion() async {
    if (!mounted) return;
    try {
      final player = _audio ??= AudioPlayer();
      await player.play(AssetSource('bomb_burst.wav'));
    } on PlatformException catch (error) {
      debugPrint('Bomb sound unavailable: ${error.message}');
    } on MissingPluginException {
      debugPrint('Bomb audio plugin unavailable.');
    } on Object catch (error) {
      debugPrint('Bomb sound stopped: $error');
    }
  }

  Future<void> _disposeAudio(AudioPlayer player) async {
    try {
      await player.dispose();
    } on PlatformException catch (error) {
      debugPrint('Could not dispose bomb audio: ${error.message}');
    } on MissingPluginException {
      // Audio is unavailable on this platform.
    }
  }

  Future<void> _confirmRestart() async {
    if (!_finished || _confirmingRestart || _loading) return;
    _confirmingRestart = true;
    final theme = GameStyle.bomb.theme(context);
    final start = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: theme,
        child: AlertDialog(
          title: Text(_t('Neue Runde starten?', 'Start a new round?')),
          content: Text(
            _t(
              'Der Timer startet mit einer neuen Kategorie.',
              'The timer starts with a new category.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_t('Abbrechen', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(_t('Runde starten', 'Start round')),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    _confirmingRestart = false;
    if (start == true) await _start();
  }

  void _pass() {
    if (_finished) return;
    if (_clock.elapsed >= _limit) {
      _finish();
      return;
    }
    setState(() => _player = (_player + 1) % widget.players.length);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clock.stop();
    final player = _audio;
    if (player != null) unawaited(_disposeAudio(player));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.players[_player];
    final category = _category;
    if (_loading || _failed || category == null) {
      return RoundPromptStatus(
        game: GameStyle.bomb,
        isGerman: widget.isGerman,
        loading: _loading,
        onRetry: _start,
      );
    }
    final prompt = _t(category.$1, category.$2);
    final (heading, description, action, label) = switch (_finished) {
      false => (
        prompt,
        _t(
          '$name ist dran. Nenne eine passende, noch nicht genannte Antwort und gib das Handy weiter.',
          '$name is up. Give an answer that fits the category and has not been used, then pass the phone.',
        ),
        _pass,
        _t('Handy weitergeben', 'Pass the phone'),
      ),
      true => (
        _t('BOOM! Die Bombe ist geplatzt', 'BOOM! The bomb exploded'),
        _t(
          '$name hatte die Bombe und verliert die Runde.\n\nKategorie: $prompt',
          '$name had the bomb and loses the round.\n\nCategory: $prompt',
        ),
        _confirmRestart,
        _t('Neue Runde', 'New round'),
      ),
    };

    return PartyRoundLayout(
      game: GameStyle.bomb,
      isGerman: widget.isGerman,
      icon: Icons.timer_rounded,
      headerIcon: _finished ? const _BombBurst() : null,
      heading: heading,
      description: description,
      actions: [
        FilledButton(onPressed: action, child: Text(label)),
        if (_finished)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_t('Zur Spielervorbereitung', 'Back to setup')),
          ),
      ],
    );
  }
}

class _BombBurst extends StatelessWidget {
  const _BombBurst();

  @override
  Widget build(BuildContext context) {
    final color = GameStyle.bomb.accent;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 650),
      builder: (context, progress, child) {
        final expansion = Curves.easeOutCubic.transform(progress);
        final flash = sin(pi * progress);
        return SizedBox.square(
          dimension: 76,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 0.5 + expansion,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: flash * 0.65),
                      width: 2,
                    ),
                  ),
                  child: const SizedBox.square(dimension: 49),
                ),
              ),
              Transform.scale(scale: 0.45 + expansion * 0.55, child: child),
            ],
          ),
        );
      },
      child: Icon(Icons.flare_rounded, size: 58, color: color),
    );
  }
}
