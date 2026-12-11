import 'package:flutter/material.dart';

import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/core/utils/localized.dart';
import 'package:prove_it/features/games/bluff/domain/bluff_rules.dart';
import 'package:prove_it/features/games/bluff/presentation/bluff_screen.dart';
import 'package:prove_it/features/games/bluff/presentation/widgets/prove_it_widgets.dart';

/// Step 2 of "Prove It!": reveal the judges, then the chosen answer.
class RoleRevealScreen extends StatefulWidget {
  const RoleRevealScreen({
    super.key,
    required this.players,
    required this.judgeCount,
    required this.question,
    required this.answers,
    required this.isGerman,
  });

  final List<String> players;
  final int judgeCount;
  final String question;
  final Map<String, String> answers;
  final bool isGerman;

  @override
  State<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends State<RoleRevealScreen> {
  // Judges, Verdächtige und THE REAL ONE werden einmal zufällig bestimmt.
  late final BluffRoles _roles = BluffRules.drawRoles(
    widget.players,
    widget.judgeCount,
  );

  // Nur diese Antwort wird später gezeigt.
  late final String _selectedAnswer = widget.answers[_roles.realOne]!;

  bool _showAnswer = false;

  String _translate(String de, String en) => tr(widget.isGerman, de, en);

  void _revealAnswer() {
    setState(() {
      _showAnswer = true;
    });
  }

  void _startBluffRound() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => BluffScreen(
          question: widget.question,
          answer: _selectedAnswer,
          roles: _roles,
          players: widget.players,
          judgeCount: widget.judgeCount,
          isGerman: widget.isGerman,
        ),
      ),
    );
  }

  // ERSTER BILDSCHIRM: JUDGES
  Widget _judgesScreen() {
    final judges = _roles.judges;
    final singleJudge = judges.length == 1;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const ProveItIconBadge(icon: Icons.gavel_rounded),
        const SizedBox(height: 28),
        Text(
          singleJudge ? 'THE JUDGE IS...' : 'THE JUDGES ARE...',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _translate(
            singleJudge
                ? 'Der Judge wurde ausgelost!'
                : 'Die Judges wurden ausgelost!',
            singleJudge
                ? 'The judge has been selected!'
                : 'The judges have been selected!',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: ProveItColors.muted),
        ),
        const SizedBox(height: 26),
        ProveItCard(
          child: Column(
            children: [
              for (final (index, judge) in judges.indexed) ...[
                if (index > 0)
                  const Divider(color: ProveItColors.divider, height: 28),
                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: const BoxDecoration(
                        color: ProveItColors.avatar,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.gavel_rounded,
                        color: ProveItColors.lightPurple,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        judge.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          color: ProveItColors.lightPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        ProveItCard(
          child: Column(
            children: [
              const Icon(
                Icons.groups_rounded,
                color: ProveItColors.accent,
                size: 35,
              ),
              const SizedBox(height: 12),
              Text(
                _translate(
                  singleJudge
                      ? 'Finde heraus, wer die Wahrheit sagt!'
                      : 'Ihr seid ein Team!',
                  singleJudge
                      ? 'Find out who is telling the truth!'
                      : 'You are a team!',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ProveItColors.lightPurple,
                ),
              ),
              if (!singleJudge) ...[
                const SizedBox(height: 10),
                Text(
                  _translate(
                    'Findet gemeinsam heraus, wer die Wahrheit sagt.',
                    'Work together to find out who is telling the truth.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: ProveItColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 30),
        ProveItPrimaryButton(
          label: _translate('ANTWORT AUFDECKEN', 'REVEAL ANSWER'),
          icon: Icons.visibility_rounded,
          onPressed: _revealAnswer,
        ),
      ],
    );
  }

  // ZWEITER BILDSCHIRM: ANTWORT AUFDECKEN
  Widget _answerRevealScreen() {
    return Column(
      children: [
        const ProveItIconBadge(icon: Icons.visibility_rounded),
        const SizedBox(height: 25),
        Text(
          _translate('DIE ANTWORT', 'THE ANSWER'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: ProveItColors.lightPurple,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _translate(
            'Wem gehört diese Antwort wirklich?',
            'Who really wrote this answer?',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: ProveItColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 24),
        ProveItCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _translate('DIE FRAGE', 'THE QUESTION'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: ProveItColors.accent,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.question,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ProveItHighlightCard(
          child: Column(
            children: [
              const Icon(
                Icons.format_quote_rounded,
                size: 38,
                color: ProveItColors.accent,
              ),
              const SizedBox(height: 15),
              Text(
                _selectedAnswer,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  height: 1.35,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          _translate(
            'Alle Nicht-Judges behaupten, diese Antwort geschrieben zu haben.\n'
                'Nur eine Person sagt die Wahrheit!',
            'Every non-judge claims to have written this answer.\n'
                'Only one person is telling the truth!',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: ProveItColors.muted,
            height: 1.5,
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
                    Icons.people_alt_rounded,
                    color: ProveItColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      _translate('DIE VERDÄCHTIGEN', 'THE SUSPECTS'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: ProveItColors.lightPurple,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in _roles.candidates)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: ProveItColors.chip,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        ProveItPrimaryButton(
          label: _translate('BLUFFRUNDE STARTEN', 'START BLUFF ROUND'),
          icon: Icons.play_arrow_rounded,
          onPressed: _startBluffRound,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProveItRoundScaffold(
      isGerman: widget.isGerman,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 35),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: _showAnswer ? _answerRevealScreen() : _judgesScreen(),
          ),
        ),
      ),
    );
  }
}
