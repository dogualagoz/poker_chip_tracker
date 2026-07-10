enum PlayerAction { none, fold, check, call, raise, allIn }

class Player {
  final int id;
  String name;
  int stack;
  int bet;
  int totalContributed;
  bool folded;
  bool acted;
  bool eliminated;
  PlayerAction lastAction;

  Player({
    required this.id,
    required this.name,
    required this.stack,
    this.bet = 0,
    this.totalContributed = 0,
    this.folded = false,
    this.acted = false,
    this.eliminated = false,
    this.lastAction = PlayerAction.none,
  });

  /// Live in the current hand: dealt in and has not folded.
  bool get live => !folded && !eliminated;

  /// Can still take a betting decision this round.
  bool get canAct => live && stack > 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'stack': stack,
        'bet': bet,
        'totalContributed': totalContributed,
        'folded': folded,
        'acted': acted,
        'eliminated': eliminated,
        'lastAction': lastAction.index,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as int,
        name: json['name'] as String,
        stack: json['stack'] as int,
        bet: json['bet'] as int? ?? 0,
        totalContributed: json['totalContributed'] as int? ?? 0,
        folded: json['folded'] as bool? ?? false,
        acted: json['acted'] as bool? ?? false,
        eliminated: json['eliminated'] as bool? ?? false,
        lastAction: PlayerAction.values[json['lastAction'] as int? ?? 0],
      );
}
