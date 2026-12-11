import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/core/utils/localized.dart';
import 'package:prove_it/core/utils/round_id.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/games/bluff/domain/bluff_rules.dart';
import 'package:prove_it/features/games/bluff/presentation/question_screen.dart';
import 'package:prove_it/features/games/bluff/presentation/widgets/prove_it_widgets.dart';
import 'package:prove_it/features/monetization/data/party_ads.dart';

/// Step 3 of "Prove It!": the judges eliminate suspects one by one.
///
/// If the real one is the last suspect left, the judges win. Otherwise the
/// last bluffer wins.
class BluffScreen extends StatefulWidget {
  const BluffScreen({
    super.key,
    required this.question,
    required this.answer,
    required this.roles,
    required this.players,
    required this.judgeCount,
    required this.isGerman,
  });

  final String question;
  final String answer;
  final BluffRoles roles;
  final List<String> players;
  final int judgeCount;
  final bool isGerman;

  @override
  State<BluffScreen> createState() => _BluffScreenState();
}

class _BluffScreenState extends State<BluffScreen> {
  late final List<String> _remainingPlayers = List<String>.from(
    widget.roles.candidates,
  );
  final List<String> _eliminatedPlayers = [];

  final _roundId = RoundId.generate();
  bool _finished = false;

  List<String> get _judges => widget.roles.judges;
  String get _realOne => widget.roles.realOne;

  String _translate(String de, String en) => tr(widget.isGerman, de, en);

  // Eliminierung mit Sicherheitsabfrage.
  Future<void> _confirmElimination(String player) async {
    if (_finished || !_remainingPlayers.contains(player)) {
      return;
    }

    final singleJudge = _judges.length == 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ProveItColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: ProveItColors.dialogBorder),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: ProveItColors.accent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _translate('Person eliminieren?', 'Eliminate player?'),
                  style: const TextStyle(
                    color: ProveItColors.lightPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            _translate(
              singleJudge
                  ? 'Du möchtest $player eliminieren.\n\n'
                        'Bist du sicher?\n\n'
                        'Diese Entscheidung kann nicht '
                        'rückgängig gemacht werden.'
                  : 'Ihr möchtet $player eliminieren.\n\n'
                        'Sind alle Judges einverstanden?\n\n'
                        'Diese Entscheidung kann nicht '
                        'rückgängig gemacht werden.',
              singleJudge
                  ? 'You want to eliminate $player.\n\n'
                        'Are you sure?\n\n'
                        'This decision cannot be undone.'
                  : 'You want to eliminate $player.\n\n'
                        'Do all judges agree?\n\n'
                        'This decision cannot be undone.',
            ),
            style: const TextStyle(color: Colors.white, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                _translate('ABBRECHEN', 'CANCEL'),
                style: const TextStyle(color: ProveItColors.lightPurple),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ProveItColors.accent,
                foregroundColor: ProveItColors.onAccent,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                _translate('ELIMINIEREN', 'ELIMINATE'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;
    if (!_remainingPlayers.contains(player)) return;

    setState(() {
      _remainingPlayers.remove(player);
      _eliminatedPlayers.add(player);

      // Identität bis zum Finale geheim halten.
      if (_remainingPlayers.length == 1) {
        _finished = true;
        PartyAds.completedRound();
        final last = _remainingPlayers.first;
        PartyAccount.record(
          _roundId,
          'bluff',
          widget.players,
          last == _realOne ? _judges : [last],
          specialRoles: _judges,
          eliminated: _eliminatedPlayers,
        );
      }
    });
  }

  // Nächste unabhängige Runde.
  void _nextRound() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) => QuestionScreen(
          players: List<String>.from(widget.players),
          judgeCount: widget.judgeCount,
          isGerman: widget.isGerman,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // Frage und ausgewählte Antwort.
  Widget _questionAndAnswer() {
    return Column(
      children: [
        ProveItCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _translate('DIE FRAGE', 'THE QUESTION'),
                style: const TextStyle(
                  color: ProveItColors.accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        ProveItHighlightCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const Icon(
                Icons.format_quote_rounded,
                color: ProveItColors.accent,
                size: 35,
              ),
              const SizedBox(height: 12),
              Text(
                widget.answer,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _candidateTile(String player) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: ProveItColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _confirmElimination(player),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ProveItColors.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: ProveItColors.avatar,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: ProveItColors.lightPurple,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    player,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.cancel_outlined,
                  color: ProveItColors.danger,
                  size: 29,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HAUPTSPIEL: BLUFFRUNDE
  Widget _buildBluffScreen() {
    final singleJudge = _judges.length == 1;

    return ProveItRoundScaffold(
      isGerman: widget.isGerman,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Icon(
                Icons.theater_comedy_rounded,
                size: 58,
                color: ProveItColors.accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _translate('DIE BLUFFRUNDE', 'THE BLUFF ROUND'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: ProveItColors.lightPurple,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              _translate(
                'WER BLUFFT? WER SAGT DIE WAHRHEIT?',
                "WHO'S BLUFFING? WHO'S TELLING THE TRUTH?",
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: ProveItColors.muted,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            _questionAndAnswer(),
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _translate('DIE VERDÄCHTIGEN', 'THE SUSPECTS'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ProveItColors.lightPurple,
                    ),
                  ),
                ),
                Text(
                  _translate(
                    '${_remainingPlayers.length} ÜBRIG',
                    '${_remainingPlayers.length} LEFT',
                  ),
                  style: const TextStyle(
                    color: ProveItColors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            ProveItCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.gavel_rounded,
                    size: 30,
                    color: ProveItColors.accent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _translate(
                      singleJudge
                          ? 'Wem glaubst du nicht?'
                          : 'Wem glaubt ihr nicht?',
                      'Who do you not believe?',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ProveItColors.lightPurple,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!singleJudge) ...[
                    const SizedBox(height: 10),
                    Text(
                      _translate(
                        'Alle Judges müssen sich auf eine Person einigen.',
                        'All judges must agree on one player.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ProveItColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final player in _remainingPlayers) _candidateTile(player),
            const SizedBox(height: 12),
            Text(
              _translate(
                'Tippe auf eine Person, um ihre Eliminierung zu bestätigen.',
                'Tap a player to confirm their elimination.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: ProveItColors.muted),
            ),
            if (_eliminatedPlayers.isNotEmpty) ...[
              const SizedBox(height: 30),
              Text(
                _translate('BEREITS ELIMINIERT', 'ALREADY ELIMINATED'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ProveItColors.lightPurple,
                ),
              ),
              const SizedBox(height: 12),
              ProveItCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (index, name) in _eliminatedPlayers.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.close_rounded,
                              color: ProveItColors.danger,
                              size: 19,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${index + 1}. $name',
                                style: const TextStyle(
                                  color: ProveItColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // FINALE UND GEWINNER
  Widget _buildFinalScreen() {
    final lastPlayer = _remainingPlayers.first;
    final judgesWon = lastPlayer == _realOne;

    return ProveItRoundScaffold(
      isGerman: widget.isGerman,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 35),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              children: [
                ProveItIconBadge(
                  icon: judgesWon
                      ? Icons.emoji_events_rounded
                      : Icons.theater_comedy_rounded,
                  size: 110,
                  iconSize: 62,
                ),
                const SizedBox(height: 27),
                Text(
                  judgesWon
                      ? 'THE JUDGES &\nTHE REAL ONE WIN!'
                      : 'THE BLUFFER WINS!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: ProveItColors.lightPurple,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  judgesWon
                      ? _translate(
                          'Ihr habt die Wahrheit gefunden!',
                          'You found the truth!',
                        )
                      : _translate(
                          'Die Judges wurden getäuscht!',
                          'The judges were fooled!',
                        ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: ProveItColors.muted,
                  ),
                ),
                const SizedBox(height: 25),
                ProveItCard(
                  child: Column(
                    children: [
                      Text(
                        judgesWon
                            ? _translate(
                                'LETZTE VERDÄCHTIGE PERSON',
                                'LAST SUSPECT',
                              )
                            : _translate('GEWINNER', 'WINNER'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ProveItColors.accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 13),
                      Text(
                        lastPlayer.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                // THE REAL ONE erst jetzt enthüllen.
                ProveItHighlightCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.visibility_rounded,
                        size: 38,
                        color: ProveItColors.accent,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'THE REAL ONE WAS...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ProveItColors.lightPurple,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _realOne.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                ProveItCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.format_list_numbered_rounded,
                            color: ProveItColors.accent,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              _translate(
                                'ELIMINIERUNGSREIHENFOLGE',
                                'ELIMINATION ORDER',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: ProveItColors.lightPurple,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (final (index, name) in _eliminatedPlayers.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              Container(
                                width: 27,
                                height: 27,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: ProveItColors.avatar,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: ProveItColors.lightPurple,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                              const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: ProveItColors.danger,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                ProveItPrimaryButton(
                  label: _translate('NÄCHSTE RUNDE', 'NEXT ROUND'),
                  icon: Icons.refresh_rounded,
                  onPressed: _nextRound,
                ),
                const SizedBox(height: 14),
                ProveItSecondaryButton(
                  label: _translate('HAUPTMENÜ', 'MAIN MENU'),
                  icon: Icons.home_rounded,
                  onPressed: _goHome,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _finished ? _buildFinalScreen() : _buildBluffScreen();
  }
}
