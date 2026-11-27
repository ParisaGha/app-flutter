
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_style.dart';
import 'party_account.dart';
import 'round_roster_button.dart';
import 'question_screen.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Set<String> _selectedPlayers = {};

  int _judgeCount = 1;
  bool _isLoading = true;
  bool _loadFailed = false;
  String _language = 'de';

  bool get isGerman => _language == 'de';

  static const Color _background = Color(0xFF130D21);
  static const Color _cardColor = Color(0xFF281A3E);
  static const Color _accent = Color(0xFFB585F9);
  static const Color _lightPurple = Color(0xFFE5D1FF);
  static const Color _muted = Color(0xFFBBA9D0);

  // Bisherige Judge-Empfehlung beibehalten
  int _recommendedJudges(int playerCount) {
    if (playerCount <= 5) return 1;
    if (playerCount <= 8) return 2;
    if (playerCount <= 11) return 3;
    if (playerCount <= 14) return 4;
    return 5;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Gespeicherte Spieler und Sprache laden
  Future<void> _loadData() async {
    try {
      final saved = await PartyAccount.playerNames();
      final savedPlayers = saved.take(20).toList();

      final savedLanguage =
          await _prefs.getString('language');

      if (!mounted) return;

      setState(() {
        _selectedPlayers = PartyAccount.client == null
            ? savedPlayers.toSet()
            : savedPlayers.take(1).toSet();
        _language = savedLanguage == 'en' ? 'en' : 'de';

        // Judge-Anzahl passend zur Spielerzahl begrenzen
        final maximum = _calculateMaxJudges(_selectedPlayers.length);

        _judgeCount = _recommendedJudges(
          _selectedPlayers.length,
        ).clamp(1, maximum);

        _isLoading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loadFailed = true; _isLoading = false; });
    }
  }

  int _calculateMaxJudges(int playerCount) {
    final available = playerCount - 2;

    if (available < 1) return 1;
    if (available > 5) return 5;

    return available;
  }

  // Mindestens zwei Nicht-Judges müssen übrig bleiben
  int get _maxJudges {
    return _calculateMaxJudges(_selectedPlayers.length);
  }

  // Zur Fragerunde wechseln
  void _startRound() {
    if (_selectedPlayers.length < 3) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestionScreen(
          players: _selectedPlayers.toList(),
          judgeCount: _judgeCount,
        ),
      ),
    );
  }

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF493267),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedPlayers.length;
    final canStart = selectedCount >= 3;

    final recommended = _recommendedJudges(
      selectedCount,
    ).clamp(1, _maxJudges);

    return Scaffold(
      backgroundColor: _background,

      appBar: AppBar(
        backgroundColor: _background,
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
            color: _lightPurple,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: _accent,
              ),
            )
          : _loadFailed
          ? Center(child: OutlinedButton(
              onPressed: () { setState(() => _isLoading = true); _loadData(); },
              child: Text(isGerman ? 'Spieler erneut laden' : 'Reload players'),
            ))
          : SafeArea(
              child: Column(
                children: [
                  // Scrollbarer Inhalt
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: [
                          GameStartHeader(
                            game: GameStyle.bluff,
                            isGerman: isGerman,
                            onStart: canStart ? _startRound : null,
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
                          // Judge-Auswahl
                          _sectionCard(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.gavel_rounded,
                                      color: _accent,
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'JUDGES',
                                        style: TextStyle(
                                          color: _lightPurple,
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 16,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isGerman
                                          ? 'Anzahl der Judges'
                                          : 'Number of judges',
                                      style: const TextStyle(
                                        fontSize: 15,
                                      ),
                                    ),

                                    Text(
                                      '$_judgeCount',
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight:
                                            FontWeight.w900,
                                        color: _accent,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: _accent,
                                    inactiveTrackColor:
                                        const Color(0xFF60477D),
                                    thumbColor: _lightPurple,
                                  ),
                                  child: Slider(
                                    min: 1,
                                    max: _maxJudges.toDouble(),
                                    divisions: _maxJudges > 1
                                        ? _maxJudges - 1
                                        : null,
                                    value: _judgeCount.toDouble(),
                                    onChanged: canStart
                                        ? (value) {
                                            setState(() {
                                              _judgeCount = value.round();
                                            });
                                          }
                                        : null,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  isGerman
                                      ? 'Empfehlung: $recommended '
                                        'Judge(s) bei $selectedCount Spielern'
                                      : 'Recommended: $recommended '
                                        'judge(s) for $selectedCount players',
                                  style: const TextStyle(
                                    color: _accent,
                                    fontWeight:
                                        FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  isGerman
                                      ? 'Mindestens zwei Spieler müssen '
                                        'Nicht-Judges bleiben.'
                                      : 'At least two players must '
                                        'remain non-judges.',
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),

                ],
              ),
            ),
    );
  }
}
