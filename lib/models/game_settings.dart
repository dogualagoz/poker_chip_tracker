import 'blind_level.dart';

class GameSettings {
  List<String> playerNames;
  int startingStack;
  List<BlindLevel> blindLevels;

  GameSettings({
    required this.playerNames,
    required this.startingStack,
    required this.blindLevels,
  });

  factory GameSettings.defaults() => GameSettings(
        playerNames: [],
        startingStack: 5000,
        blindLevels: [
          BlindLevel(sb: 10, bb: 20),
          BlindLevel(sb: 25, bb: 50),
          BlindLevel(sb: 50, bb: 100, ante: 10),
          BlindLevel(sb: 75, bb: 150, ante: 25),
        ],
      );

  Map<String, dynamic> toJson() => {
        'playerNames': playerNames,
        'startingStack': startingStack,
        'blindLevels': blindLevels.map((l) => l.toJson()).toList(),
      };

  factory GameSettings.fromJson(Map<String, dynamic> json) => GameSettings(
        playerNames: (json['playerNames'] as List).cast<String>(),
        startingStack: json['startingStack'] as int,
        blindLevels: (json['blindLevels'] as List)
            .map((l) => BlindLevel.fromJson(l as Map<String, dynamic>))
            .toList(),
      );
}
