import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../format.dart';
import '../l10n/app_localizations.dart';
import '../logic/game_engine.dart';
import '../theme.dart';
import 'seat_pod.dart';

/// The oval felt table with seat pods around it and pot/community cards in
/// the middle. Seats are placed on an ellipse starting at 12 o'clock.
class PokerTable extends StatelessWidget {
  final GameEngine engine;

  const PokerTable({super.key, required this.engine});

  static Offset seatFraction(int i, int n) {
    final angle = (-90 + 360 / n * i) * math.pi / 180;
    return Offset(0.5 + 0.40 * math.cos(angle), 0.5 + 0.38 * math.sin(angle));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final players = engine.players;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Felt
            Positioned.fill(
              left: w * 0.02,
              right: w * 0.02,
              top: h * 0.02,
              bottom: h * 0.02,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(
                      Radius.elliptical(w / 2, h * 0.58)),
                  gradient: const RadialGradient(
                    center: Alignment(0, -0.2),
                    radius: 1.1,
                    colors: [AppColors.feltLight, AppColors.felt],
                  ),
                  border: Border.all(
                      color: AppColors.tableRim.withValues(alpha: 0.55), width: 4),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 6)),
                  ],
                ),
              ),
            ),
            // Center: pot + community cards + phase chips
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t.potLabel,
                      style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDim)),
                  Text(fmt(context, engine.pot),
                      style: serif(32, weight: FontWeight.w800, color: AppColors.goldBright)),
                  const SizedBox(height: 8),
                  _CommunityCards(phase: engine.phase),
                  const SizedBox(height: 10),
                  _PhaseChips(phase: engine.phase, t: t),
                ],
              ),
            ),
            // Seats
            for (var i = 0; i < players.length; i++)
              Positioned(
                left: seatFraction(i, players.length).dx * w,
                top: seatFraction(i, players.length).dy * h,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, -0.5),
                  child: SeatPod(
                    player: players[i],
                    stack: players[i].stack,
                    isActive: engine.activePlayer == players[i],
                    isDealer: i == engine.dealerIndex && !players[i].eliminated,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CommunityCards extends StatelessWidget {
  final GamePhase phase;
  const _CommunityCards({required this.phase});

  @override
  Widget build(BuildContext context) {
    final revealed = const {GamePhase.preflop: 0, GamePhase.flop: 3, GamePhase.turn: 4, GamePhase.river: 5}[phase]!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Container(
            width: 30,
            height: 42,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: i < revealed ? AppColors.cardFace : AppColors.cardHidden,
              border: Border.all(
                  color: i < revealed ? AppColors.cardBorder : AppColors.cardHiddenBorder,
                  width: 2),
            ),
          ),
      ],
    );
  }
}

class _PhaseChips extends StatelessWidget {
  final GamePhase phase;
  final AppLocalizations t;
  const _PhaseChips({required this.phase, required this.t});

  @override
  Widget build(BuildContext context) {
    final labels = {
      GamePhase.preflop: t.phasePreflop,
      GamePhase.flop: t.phaseFlop,
      GamePhase.turn: t.phaseTurn,
      GamePhase.river: t.phaseRiver,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final ph in GamePhase.values)
          Container(
            margin: EdgeInsets.only(left: ph == GamePhase.preflop ? 0 : 6),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: ph == phase ? AppColors.gold : AppColors.cardHidden,
            ),
            child: Text(
              labels[ph]!,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: ph == phase ? AppColors.onGold : AppColors.textFaint),
            ),
          ),
      ],
    );
  }
}
