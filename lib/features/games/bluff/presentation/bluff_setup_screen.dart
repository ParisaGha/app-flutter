import 'package:flutter/material.dart';

import 'package:prove_it/core/constants/app_limits.dart';
import 'package:prove_it/core/theme/prove_it_colors.dart';
import 'package:prove_it/core/utils/localized.dart';
import 'package:prove_it/features/account/data/party_account.dart';
import 'package:prove_it/features/games/bluff/domain/bluff_rules.dart';
import 'package:prove_it/features/games/bluff/presentation/question_screen.dart';
import 'package:prove_it/features/games/shared/domain/game_style.dart';
import 'package:prove_it/features/games/shared/presentation/game_start_header.dart';
import 'package:prove_it/features/players/presentation/round_roster_button.dart';

/// Setup of "Prove It!": choose players and the number of judges.
class BluffSetupScreen extends StatefulWidget {
  const BluffSetupScreen({super.key, required this.isGerman});

  final bool isGerman;

  @override
  State<BluffSetupScreen> createState() => _BluffSetupScreenState();
}

class _BluffSetupScreenState extends State<BluffSetupScreen> {
  Set<String> _selectedPlayers = {};

  int _judgeCount = 1;
  bool _isLoading = true;
  bool _loadFailed = false;

  bool get isGerman => widget.isGerman;

  String _t(String de, String en) => tr(isGerman, de, en);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Gespeicherte Spieler laden
  Future<void> _loadData() async {
    try {
      final saved = await PartyAccount.playerNames();
      final savedPlayers = saved.take(AppLimits.maxPlayers).toList();

      if (!mounted) return;

      setState(() {
        _selectedPlayers = PartyAccount.client == null
            ? savedPlayers.toSet()
            : savedPlayers.take(1).toSet();

        // Judge-Anzahl passend zur Spielerzahl begrenzen
        _judgeCount = BluffRules.recommendedJudges(_selectedPlayers.length)
            .clamp(1, _maxJudges);

        _isLoading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _isLoading = false;
      });
    }
  }

  // Mindestens zwei Nicht-Judges müssen übrig bleiben
  int get _maxJudges => BluffRules.maxJudges(_selectedPlayers.length);

  // Zur Fragerunde wechseln
  void _startRound() {
    if (_selectedPlayers.length < BluffRules.minPlayers) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => QuestionScreen(
          players: _selectedPlayers.toList(),
          judgeCount: _judgeCount,
          isGerman: isGerman,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProveItColors.background,
      appBar: AppBar(
        backgroundColor: ProveItColors.background,
        elevation: 0,
        centerTitle: true,
        title: Text(
          GameStyle.bluff.title(isGerman),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: ProveItColors.lightPurple,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: ProveItColors.accent),
            )
          : _loadFailed
          ? Center(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _loadData();
                },
                child: Text(_t('Spieler erneut laden', 'Reload players')),
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GameStartHeader(
                      game: GameStyle.bluff,
                      isGerman: isGerman,
                      onStart: _selectedPlayers.length >= BluffRules.minPlayers
                          ? _startRound
                          : null,
                    ),
                    RoundRosterButton(
                      game: GameStyle.bluff,
                      isGerman: isGerman,
                      selected: _selectedPlayers,
                      onChanged: (members) => setState(() {
                        _selectedPlayers = members;
                        _judgeCount = _judgeCount.clamp(1, _maxJudges);
                      }),
                    ),
                    const SizedBox(height: 20),
                    _JudgeCard(
                      isGerman: isGerman,
                      judgeCount: _judgeCount,
                      maxJudges: _maxJudges,
                      playerCount: _selectedPlayers.length,
                      onChanged: (count) => setState(() => _judgeCount = count),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Slider for the number of judges with the recommendation below.
class _JudgeCard extends StatelessWidget {
  const _JudgeCard({
    required this.isGerman,
    required this.judgeCount,
    required this.maxJudges,
    required this.playerCount,
    required this.onChanged,
  });

  final bool isGerman;
  final int judgeCount;
  final int maxJudges;
  final int playerCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final canStart = playerCount >= BluffRules.minPlayers;
    final recommended = BluffRules.recommendedJudges(playerCount)
        .clamp(1, maxJudges);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ProveItColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProveItColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.gavel_rounded, color: ProveItColors.accent),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'JUDGES',
                  style: TextStyle(
                    color: ProveItColors.lightPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr(isGerman, 'Anzahl der Judges', 'Number of judges'),
                style: const TextStyle(fontSize: 15),
              ),
              Text(
                '$judgeCount',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: ProveItColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: ProveItColors.accent,
              inactiveTrackColor: ProveItColors.sliderTrack,
              thumbColor: ProveItColors.lightPurple,
            ),
            child: Slider(
              min: 1,
              max: maxJudges.toDouble(),
              divisions: maxJudges > 1 ? maxJudges - 1 : null,
              value: judgeCount.toDouble(),
              onChanged: canStart ? (value) => onChanged(value.round()) : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              isGerman,
              'Empfehlung: $recommended Judge(s) bei $playerCount Spielern',
              'Recommended: $recommended judge(s) for $playerCount players',
            ),
            style: const TextStyle(
              color: ProveItColors.accent,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tr(
              isGerman,
              'Mindestens zwei Spieler müssen Nicht-Judges bleiben.',
              'At least two players must remain non-judges.',
            ),
            style: const TextStyle(color: ProveItColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
