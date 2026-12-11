import 'dart:math';

import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/storage_keys.dart';
import 'package:prove_it/core/data/round_deck.dart';
import 'package:prove_it/core/utils/round_id.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/games/content_packs/friends_pack.dart';
import 'package:prove_it/features/games/imposter/data/imposter_word_bank.dart';
import 'package:prove_it/features/games/imposter/domain/imposter_rules.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/party_round_layout.dart';
import 'package:prove_it/features/monetization/data/party_ads.dart';
import 'package:prove_it/features/monetization/data/party_store.dart';

/// Runs one imposter round from role handoff to the result.
class ImposterScreen extends StatefulWidget {
  const ImposterScreen({
    super.key,
    required this.players,
    required this.isGerman,
    this.showHint = false,
    this.imposterCount = 1,
  });

  final List<String> players;
  final bool isGerman;
  final bool showHint;
  final int imposterCount;

  @override
  State<ImposterScreen> createState() => _ImposterScreenState();
}

class _ImposterScreenState extends State<ImposterScreen> {
  final _deck = RoundDeck(StorageKeys.usedImposterWords);
  final _random = Random();
  final _imposters = <int>{};
  ImposterWord? _word;
  String _roundId = '';
  bool _loading = false;
  bool _failed = false;
  int _player = 0;
  int _clueStarter = 0;
  int? _suspect;
  final _active = <int>[];

  int get _remainingImposters => _active.where(_imposters.contains).length;
  ImposterPhase _phase = ImposterPhase.handoff;

  List<String> get _players => widget.players;
  String _t(String de, String en) => widget.isGerman ? de : en;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  Future<void> _reset() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await PartyAds.showBetweenRounds();
      if (!mounted) return;
      final word = await _deck.draw(
        PartyStore.hasFriendsPack
            ? [...imposterWords, ...friendsWords]
            : imposterWords,
        (entry) => entry.$1,
      );
      if (!mounted) return;
      setState(() {
        _word = word;
        _roundId = RoundId.generate();
        _failed = false;
        final roleOrder = List.generate(_players.length, (index) => index)
          ..shuffle(_random);
        _imposters
          ..clear()
          ..addAll(roleOrder.take(widget.imposterCount));
        _player = 0;
        _suspect = null;
        _active
          ..clear()
          ..addAll(List.generate(_players.length, (index) => index));
        _phase = ImposterPhase.handoff;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startClueRound() {
    _clueStarter = _active[_random.nextInt(_active.length)];
    _phase = ImposterPhase.discussion;
  }

  void _hideRole() {
    setState(() {
      if (_player == _players.length - 1) {
        _startClueRound();
      } else {
        _player++;
        _phase = ImposterPhase.handoff;
      }
    });
  }

  void _eliminate() {
    final suspect = _suspect;
    if (suspect == null) return;
    setState(() {
      _active.remove(suspect);
      final remaining = _remainingImposters;
      _phase =
          ImposterRules.isRoundOver(
            remainingImposters: remaining,
            activePlayers: _active.length,
          )
          ? ImposterPhase.result
          : ImposterPhase.eliminated;
      if (_phase == ImposterPhase.result) {
        PartyAds.completedRound();
        final winners = [
          for (final (index, name) in _players.indexed)
            if (_imposters.contains(index) == (remaining > 0)) name,
        ];
        PartyAccount.record(
          _roundId,
          'imposter',
          _players,
          winners,
          specialRoles: [for (final index in _imposters) _players[index]],
          eliminated: [
            for (final (index, name) in _players.indexed)
              if (!_active.contains(index)) name,
          ],
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final entry = _word;
    if (_loading || _failed || entry == null) {
      return RoundPromptStatus(
        game: GameStyle.imposter,
        isGerman: widget.isGerman,
        loading: _loading,
        onRetry: _reset,
      );
    }
    final (de, en, hintDe, hintEn) = entry;
    final word = _t(de, en);
    final name = _players[_player];
    final isImposter = _imposters.contains(_player);
    final revealedNames = _players.indexed
        .where((entry) => _imposters.contains(entry.$1))
        .map((entry) => entry.$2)
        .join(', ');
    final multipleImposters = _imposters.length > 1;
    final (heading, description, actions) = switch (_phase) {
      ImposterPhase.handoff => (
        _t('Handy an $name geben', 'Pass the phone to $name'),
        _t(
          'Nur $name schaut jetzt auf den Bildschirm.',
          'Only $name should look at the screen now.',
        ),
        <Widget>[
          FilledButton(
            onPressed: () => setState(() => _phase = ImposterPhase.reveal),
            child: Text(_t('Rolle anzeigen', 'Show role')),
          ),
        ],
      ),
      ImposterPhase.reveal => (
        isImposter ? _t('Du bist der Imposter', 'You are the imposter') : word,
        isImposter
            ? _t(
                'Hör den anderen zu und gib einen möglichst passenden Hinweis.',
                'Listen to the others and try to give a plausible clue.',
              )
            : _t(
                'Merke dir das Wort. Gib später einen Hinweis, ohne es zu verraten.',
                'Remember the word. Give a clue later without saying it.',
              ),
        <Widget>[
          if (isImposter && widget.showHint)
            Chip(
              avatar: const Icon(Icons.lightbulb_outline_rounded, size: 18),
              label: Text(_t('Hinweis: $hintDe', 'Hint: $hintEn')),
            ),
          FilledButton(
            onPressed: _hideRole,
            child: Text(_t('Rolle verdecken', 'Hide role')),
          ),
        ],
      ),
      ImposterPhase.discussion => (
        _t('Hinweise geben', 'Give clues'),
        _t(
          '${_players[_clueStarter]} beginnt. Nennt reihum je einen Hinweis und besprecht dann, wer der Imposter sein könnte.',
          '${_players[_clueStarter]} starts. Take turns giving one clue each, then discuss who might be the imposter.',
        ),
        <Widget>[
          FilledButton(
            onPressed: () => setState(() => _phase = ImposterPhase.vote),
            child: Text(_t('Zur Abstimmung', 'Go to vote')),
          ),
        ],
      ),
      ImposterPhase.vote => (
        multipleImposters
            ? _t('Wer ist ein Imposter?', 'Who is an imposter?')
            : _t('Wer ist der Imposter?', 'Who is the imposter?'),
        _t(
          'Stimmt gemeinsam ab und wählt die Person mit den meisten Stimmen. Einigt euch bei Gleichstand auf eine Person.',
          'Vote together and select the person with the most votes. Agree on one person if there is a tie.',
        ),
        <Widget>[
          for (final index in _active)
            OutlinedButton(
              onPressed: () => setState(() => _suspect = index),
              child: Text(
                _suspect == index ? '✓ ${_players[index]}' : _players[index],
              ),
            ),
          FilledButton(
            onPressed: _suspect == null ? null : _eliminate,
            child: Text(_t('Rauswählen', 'Eliminate')),
          ),
        ],
      ),
      ImposterPhase.eliminated => (
        _t('${_players[_suspect!]} ist raus', '${_players[_suspect!]} is out'),
        _t(
          'Gebt eine weitere Runde Hinweise mit den Personen, die noch im Spiel sind.',
          'Give another round of clues with the players still in the game.',
        ),
        <Widget>[
          FilledButton(
            onPressed: () => setState(() {
              _suspect = null;
              _startClueRound();
            }),
            child: Text(_t('Nächste Hinweisrunde', 'Next clue round')),
          ),
        ],
      ),
      ImposterPhase.result => (
        _remainingImposters == 0
            ? _t('Die Gruppe gewinnt!', 'The group wins!')
            : multipleImposters
            ? _t('Die Imposter gewinnen!', 'The imposters win!')
            : _t('Der Imposter gewinnt!', 'The imposter wins!'),
        _t(
          'Imposter: $revealedNames. Das Wort war „$word“.',
          'Imposter: $revealedNames. The word was “$word”.',
        ),
        <Widget>[
          FilledButton(
            onPressed: _reset,
            child: Text(_t('Neue Runde', 'New round')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_t('Zur Spielervorbereitung', 'Back to setup')),
          ),
        ],
      ),
    };

    return PartyRoundLayout(
      game: GameStyle.imposter,
      isGerman: widget.isGerman,
      icon: Icons.visibility_off_rounded,
      heading: heading,
      description: description,
      actions: actions,
    );
  }
}
