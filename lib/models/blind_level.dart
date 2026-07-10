class BlindLevel {
  int sb;
  int bb;
  int ante;
  int durationMinutes;

  BlindLevel({
    required this.sb,
    required this.bb,
    this.ante = 0,
    this.durationMinutes = 15,
  });

  BlindLevel doubled() => BlindLevel(
        sb: sb * 2,
        bb: bb * 2,
        ante: ante * 2,
        durationMinutes: durationMinutes,
      );

  Map<String, dynamic> toJson() =>
      {'sb': sb, 'bb': bb, 'ante': ante, 'duration': durationMinutes};

  factory BlindLevel.fromJson(Map<String, dynamic> json) => BlindLevel(
        sb: json['sb'] as int,
        bb: json['bb'] as int,
        ante: json['ante'] as int? ?? 0,
        durationMinutes: json['duration'] as int? ?? 15,
      );
}
