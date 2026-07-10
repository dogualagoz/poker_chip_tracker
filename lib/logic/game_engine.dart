import '../models/blind_level.dart';
import '../models/game_settings.dart';
import '../models/player.dart';

enum GamePhase { preflop, flop, turn, river }

enum HandStage { betting, showdown, finished }

class Pot {
  final int amount;
  final List<Player> eligible;
  Pot(this.amount, this.eligible);
}

/// Pure-Dart poker chip tracker engine. No card evaluation: the app tracks
/// stacks, bets, pots and blinds; winners are picked by the players.
class GameEngine {
  final List<Player> players;
  final List<BlindLevel> blindLevels;

  int dealerIndex;
  int currentPlayerIndex;
  GamePhase phase;
  HandStage stage;
  int pot;
  int currentBet;
  int lastRaiseSize;
  bool bettingClosed;

  int currentLevelIndex;
  int levelTimeRemaining; // seconds
  bool paused;

  int handsPlayed;
  int biggestPot;

  /// Showdown bookkeeping: pot index -> selected winner player ids / confirmed.
  final Map<int, List<int>> showdownWinners = {};
  final Set<int> confirmedPots = {};
  List<Pot> _showdownPots = [];

  GameEngine._({
    required this.players,
    required this.blindLevels,
    this.dealerIndex = 0,
    this.currentPlayerIndex = 0,
    this.phase = GamePhase.preflop,
    this.stage = HandStage.betting,
    this.pot = 0,
    this.currentBet = 0,
    this.lastRaiseSize = 0,
    this.bettingClosed = false,
    this.currentLevelIndex = 0,
    this.levelTimeRemaining = 0,
    this.paused = false,
    this.handsPlayed = 1,
    this.biggestPot = 0,
  });

  factory GameEngine.start(GameSettings settings) {
    assert(settings.playerNames.length >= 2);
    final players = [
      for (var i = 0; i < settings.playerNames.length; i++)
        Player(id: i, name: settings.playerNames[i], stack: settings.startingStack),
    ];
    final engine = GameEngine._(
      players: players,
      blindLevels: settings.blindLevels,
      levelTimeRemaining: settings.blindLevels.first.durationMinutes * 60,
    );
    engine._startHand();
    return engine;
  }

  BlindLevel get level =>
      blindLevels[currentLevelIndex.clamp(0, blindLevels.length - 1)];

  Player? get activePlayer =>
      stage == HandStage.betting && !bettingClosed && players.isNotEmpty
          ? players[currentPlayerIndex]
          : null;

  List<Player> get livePlayers => players.where((p) => p.live).toList();

  int get callAmount {
    final p = activePlayer;
    if (p == null) return 0;
    final diff = currentBet - p.bet;
    return diff < 0 ? 0 : (diff > p.stack ? p.stack : diff);
  }

  int get minRaiseTo {
    final p = activePlayer;
    if (p == null) return 0;
    final min = currentBet + (lastRaiseSize > 0 ? lastRaiseSize : level.bb);
    return min > maxRaiseTo ? maxRaiseTo : min;
  }

  int get maxRaiseTo => activePlayer == null ? 0 : activePlayer!.stack + activePlayer!.bet;

  bool get canRaise => activePlayer != null && maxRaiseTo > currentBet;

  // ---------- hand lifecycle ----------

  int _nextFrom(int fromIdx, bool Function(Player) test) {
    for (var step = 1; step <= players.length; step++) {
      final idx = (fromIdx + step) % players.length;
      if (test(players[idx])) return idx;
    }
    return fromIdx;
  }

  void _startHand() {
    for (final p in players) {
      p.bet = 0;
      p.totalContributed = 0;
      p.folded = false;
      p.acted = false;
      p.lastAction = PlayerAction.none;
    }
    showdownWinners.clear();
    confirmedPots.clear();
    _showdownPots = [];
    phase = GamePhase.preflop;
    stage = HandStage.betting;
    bettingClosed = false;
    pot = 0;

    final dealtIn = players.where((p) => !p.eliminated).length;
    final headsUp = dealtIn == 2;
    // Heads-up: dealer posts SB and acts first preflop.
    final sbIdx = headsUp ? dealerIndex : _nextFrom(dealerIndex, (p) => !p.eliminated);
    final bbIdx = _nextFrom(sbIdx, (p) => !p.eliminated);

    if (level.ante > 0) {
      // Antes go to the pot without counting toward the street bet.
      for (final p in players.where((p) => !p.eliminated)) {
        final a = level.ante > p.stack ? p.stack : level.ante;
        p.stack -= a;
        p.totalContributed += a;
        pot += a;
      }
    }
    _contribute(players[sbIdx], level.sb);
    _contribute(players[bbIdx], level.bb);
    currentBet = players[sbIdx].bet > players[bbIdx].bet
        ? players[sbIdx].bet
        : players[bbIdx].bet;
    lastRaiseSize = level.bb;

    currentPlayerIndex = _nextFrom(bbIdx, (p) => p.canAct);
    if (!players[currentPlayerIndex].canAct) {
      _fastForwardToShowdownCta();
    }
  }

  void _contribute(Player p, int amount) {
    final a = amount > p.stack ? p.stack : amount;
    p.stack -= a;
    p.bet += a;
    p.totalContributed += a;
    pot += a;
  }

  // ---------- betting actions ----------

  void fold() {
    final p = activePlayer;
    if (p == null) return;
    p.folded = true;
    p.acted = true;
    p.lastAction = PlayerAction.fold;
    _afterAction();
  }

  void checkCall() {
    final p = activePlayer;
    if (p == null) return;
    final diff = callAmount;
    if (diff <= 0) {
      p.lastAction = PlayerAction.check;
    } else {
      _payToBet(p, p.bet + diff);
      p.lastAction = p.stack == 0 ? PlayerAction.allIn : PlayerAction.call;
    }
    p.acted = true;
    _afterAction();
  }

  void raiseTo(int target) {
    final p = activePlayer;
    if (p == null || !canRaise) return;
    var clamped = target;
    if (clamped > maxRaiseTo) clamped = maxRaiseTo;
    if (clamped < minRaiseTo) clamped = minRaiseTo;
    if (clamped <= currentBet) return;
    _applyBetIncrease(p, clamped);
    _afterAction();
  }

  void allIn() {
    final p = activePlayer;
    if (p == null) return;
    final target = p.stack + p.bet;
    if (target > currentBet) {
      _applyBetIncrease(p, target);
    } else {
      _payToBet(p, target);
      p.lastAction = PlayerAction.allIn;
      p.acted = true;
    }
    _afterAction();
  }

  void _payToBet(Player p, int newBet) {
    final diff = newBet - p.bet;
    p.stack -= diff;
    p.bet = newBet;
    p.totalContributed += diff;
    pot += diff;
  }

  void _applyBetIncrease(Player p, int newBet) {
    _payToBet(p, newBet);
    final raiseSize = newBet - currentBet;
    if (raiseSize > lastRaiseSize) lastRaiseSize = raiseSize;
    currentBet = newBet;
    p.lastAction = p.stack == 0 ? PlayerAction.allIn : PlayerAction.raise;
    p.acted = true;
    for (final other in players) {
      if (other != p && other.canAct) other.acted = false;
    }
  }

  void _afterAction() {
    if (livePlayers.length <= 1) {
      goToShowdown();
      return;
    }
    final roundOver = livePlayers
        .every((p) => p.stack == 0 || (p.acted && p.bet == currentBet));
    if (!roundOver) {
      currentPlayerIndex = _nextFrom(currentPlayerIndex, (p) => p.canAct && !(p.acted && p.bet == currentBet));
      return;
    }
    _advancePhase();
  }

  void _advancePhase() {
    if (phase == GamePhase.river) {
      bettingClosed = true;
      return;
    }
    phase = GamePhase.values[phase.index + 1];
    currentBet = 0;
    lastRaiseSize = 0;
    for (final p in players) {
      p.bet = 0;
      if (p.live) {
        p.acted = false;
        if (p.lastAction != PlayerAction.allIn) p.lastAction = PlayerAction.none;
      }
    }
    if (players.where((p) => p.canAct).length < 2) {
      _fastForwardToShowdownCta();
      return;
    }
    currentPlayerIndex = _nextFrom(dealerIndex, (p) => p.canAct);
  }

  /// Everyone (or all but one) is all-in: no more decisions, reveal to river.
  void _fastForwardToShowdownCta() {
    phase = GamePhase.river;
    bettingClosed = true;
  }

  // ---------- showdown ----------

  void goToShowdown() {
    if (biggestPot < pot) biggestPot = pot;
    stage = HandStage.showdown;
    bettingClosed = true;
    _showdownPots = computePots();
    showdownWinners.clear();
    confirmedPots.clear();
    // Fold-out: a single live player wins by default; preselect them.
    final live = livePlayers;
    if (live.length == 1) {
      for (var i = 0; i < _showdownPots.length; i++) {
        showdownWinners[i] = [live.first.id];
      }
    }
  }

  List<Pot> get showdownPots => _showdownPots;

  /// Layered side-pot computation: each contribution level forms a pot slice;
  /// folded players' chips stay in the slice but they are not eligible.
  List<Pot> computePots() {
    final levels = players
        .map((p) => p.totalContributed)
        .where((c) => c > 0)
        .toSet()
        .toList()
      ..sort();
    final pots = <Pot>[];
    var prev = 0;
    for (final lvl in levels) {
      final layerPlayers =
          players.where((p) => p.totalContributed >= lvl).toList();
      final amount = (lvl - prev) * layerPlayers.length;
      final eligible = layerPlayers.where((p) => p.live).toList();
      if (amount > 0 && eligible.isNotEmpty) {
        final last = pots.isEmpty ? null : pots.last;
        if (last != null &&
            last.eligible.length == eligible.length &&
            last.eligible.every(eligible.contains)) {
          pots[pots.length - 1] = Pot(last.amount + amount, eligible);
        } else {
          pots.add(Pot(amount, eligible));
        }
      }
      prev = lvl;
    }
    if (pots.isEmpty) pots.add(Pot(pot, livePlayers));
    return pots;
  }

  void toggleWinner(int potIndex, int playerId) {
    if (confirmedPots.contains(potIndex)) return;
    final list = showdownWinners.putIfAbsent(potIndex, () => []);
    if (!list.remove(playerId)) list.add(playerId);
  }

  bool confirmPot(int potIndex) {
    if (confirmedPots.contains(potIndex)) return false;
    final winners = showdownWinners[potIndex] ?? [];
    if (winners.isEmpty || potIndex >= _showdownPots.length) return false;
    final amount = _showdownPots[potIndex].amount;
    final share = amount ~/ winners.length;
    var remainder = amount - share * winners.length;
    for (final id in winners) {
      final p = players.firstWhere((p) => p.id == id);
      p.stack += share + (remainder > 0 ? 1 : 0);
      if (remainder > 0) remainder--;
    }
    confirmedPots.add(potIndex);
    return true;
  }

  bool get allPotsConfirmed =>
      _showdownPots.isNotEmpty &&
      confirmedPots.length >= _showdownPots.length;

  /// Starts the next hand. Returns false when the game is over instead.
  bool nextHand() {
    for (final p in players) {
      if (p.stack <= 0) p.eliminated = true;
    }
    if (players.where((p) => !p.eliminated).length < 2) {
      stage = HandStage.finished;
      return false;
    }
    dealerIndex = _nextFrom(dealerIndex, (p) => !p.eliminated);
    handsPlayed++;
    _startHand();
    return true;
  }

  void endGame() => stage = HandStage.finished;

  // ---------- level timer ----------

  /// Advances the level clock by one second. Call once per second while the
  /// game screen is visible and not paused.
  void tick() {
    if (paused) return;
    if (levelTimeRemaining > 1) {
      levelTimeRemaining--;
      return;
    }
    if (currentLevelIndex + 1 < blindLevels.length) {
      currentLevelIndex++;
      levelTimeRemaining = level.durationMinutes * 60;
    } else {
      levelTimeRemaining = 0;
    }
  }

  // ---------- persistence ----------

  Map<String, dynamic> toJson() => {
        'players': players.map((p) => p.toJson()).toList(),
        'blindLevels': blindLevels.map((l) => l.toJson()).toList(),
        'dealerIndex': dealerIndex,
        'currentPlayerIndex': currentPlayerIndex,
        'phase': phase.index,
        'stage': stage.index,
        'pot': pot,
        'currentBet': currentBet,
        'lastRaiseSize': lastRaiseSize,
        'bettingClosed': bettingClosed,
        'currentLevelIndex': currentLevelIndex,
        'levelTimeRemaining': levelTimeRemaining,
        'paused': paused,
        'handsPlayed': handsPlayed,
        'biggestPot': biggestPot,
        'showdownWinners':
            showdownWinners.map((k, v) => MapEntry(k.toString(), v)),
        'confirmedPots': confirmedPots.toList(),
      };

  factory GameEngine.fromJson(Map<String, dynamic> json) {
    final engine = GameEngine._(
      players: (json['players'] as List)
          .map((p) => Player.fromJson(p as Map<String, dynamic>))
          .toList(),
      blindLevels: (json['blindLevels'] as List)
          .map((l) => BlindLevel.fromJson(l as Map<String, dynamic>))
          .toList(),
      dealerIndex: json['dealerIndex'] as int,
      currentPlayerIndex: json['currentPlayerIndex'] as int,
      phase: GamePhase.values[json['phase'] as int],
      stage: HandStage.values[json['stage'] as int],
      pot: json['pot'] as int,
      currentBet: json['currentBet'] as int,
      lastRaiseSize: json['lastRaiseSize'] as int? ?? 0,
      bettingClosed: json['bettingClosed'] as bool,
      currentLevelIndex: json['currentLevelIndex'] as int,
      levelTimeRemaining: json['levelTimeRemaining'] as int,
      paused: json['paused'] as bool? ?? false,
      handsPlayed: json['handsPlayed'] as int,
      biggestPot: json['biggestPot'] as int,
    );
    (json['showdownWinners'] as Map<String, dynamic>? ?? {}).forEach(
        (k, v) => engine.showdownWinners[int.parse(k)] = (v as List).cast<int>());
    engine.confirmedPots
        .addAll((json['confirmedPots'] as List? ?? []).cast<int>());
    if (engine.stage == HandStage.showdown) {
      engine._showdownPots = engine.computePots();
    }
    return engine;
  }
}
