import 'package:flutter_test/flutter_test.dart';
import 'package:poker_chip_tracker/logic/game_engine.dart';
import 'package:poker_chip_tracker/models/blind_level.dart';
import 'package:poker_chip_tracker/models/game_settings.dart';

GameSettings settings(int n, {int stack = 1000, int ante = 0}) => GameSettings(
      playerNames: List.generate(n, (i) => 'P$i'),
      startingStack: stack,
      blindLevels: [
        BlindLevel(sb: 10, bb: 20, ante: ante, durationMinutes: 1),
        BlindLevel(sb: 25, bb: 50, durationMinutes: 1),
      ],
    );

void main() {
  group('hand start', () {
    test('posts blinds and antes, first actor is UTG', () {
      final e = GameEngine.start(settings(4, ante: 5));
      // dealer 0, sb 1, bb 2, UTG 3
      expect(e.players[1].bet, 10); // ante is not part of the street bet
      expect(e.players[1].totalContributed, 15);
      expect(e.players[2].totalContributed, 25);
      expect(e.pot, 10 + 20 + 4 * 5);
      expect(e.currentPlayerIndex, 3);
      expect(e.currentBet, 20);
    });

    test('heads-up: dealer is SB and acts first preflop', () {
      final e = GameEngine.start(settings(2));
      expect(e.players[0].totalContributed, 10);
      expect(e.players[1].totalContributed, 20);
      expect(e.currentPlayerIndex, 0);
    });
  });

  group('betting round', () {
    test('calls around, BB gets option, check advances to flop', () {
      final e = GameEngine.start(settings(3));
      // dealer 0, sb 1, bb 2, first actor 0
      e.checkCall(); // P0 calls 20
      e.checkCall(); // P1 (sb) completes
      expect(e.phase, GamePhase.preflop);
      expect(e.currentPlayerIndex, 2); // BB option
      e.checkCall(); // BB checks
      expect(e.phase, GamePhase.flop);
      expect(e.currentBet, 0);
      expect(e.currentPlayerIndex, 1); // first live left of dealer
      expect(e.pot, 60);
    });

    test('raise reopens action', () {
      final e = GameEngine.start(settings(3));
      e.checkCall(); // P0 calls
      e.raiseTo(60); // P1 raises to 60
      expect(e.currentBet, 60);
      expect(e.players[0].acted, isFalse);
      e.checkCall(); // P2 calls 40 more
      e.checkCall(); // P0 calls 40 more
      expect(e.phase, GamePhase.flop);
      expect(e.pot, 180);
    });

    test('min raise is currentBet + last raise size', () {
      final e = GameEngine.start(settings(3, stack: 10000));
      expect(e.minRaiseTo, 40); // bb 20 + raise 20
      e.raiseTo(100); // raise size 80
      expect(e.minRaiseTo, 180);
    });

    test('fold-out ends hand immediately with auto winner', () {
      final e = GameEngine.start(settings(3));
      e.fold(); // P0
      e.fold(); // P1 -> only BB live
      expect(e.stage, HandStage.showdown);
      expect(e.showdownPots.length, 1);
      expect(e.showdownWinners[0], [2]);
      expect(e.confirmPot(0), isTrue);
      expect(e.players[2].stack, 1000 - 20 + 30);
    });

    test('all all-in fast-forwards to river showdown CTA', () {
      final e = GameEngine.start(settings(2));
      e.allIn(); // dealer/SB shoves
      e.checkCall(); // BB calls all-in
      expect(e.bettingClosed, isTrue);
      expect(e.phase, GamePhase.river);
      expect(e.stage, HandStage.betting); // waits for showdown CTA
      e.goToShowdown();
      expect(e.stage, HandStage.showdown);
      expect(e.biggestPot, 2000);
    });
  });

  group('showdown pots', () {
    test('side pot when short stack is all-in', () {
      final e = GameEngine.start(settings(3, stack: 1000));
      // Make P0 short before acting.
      e.players[0].stack = 80;
      e.allIn(); // P0 all-in for 80
      e.checkCall(); // P1 calls 80
      e.checkCall(); // P2 calls 80 (had 20 in)
      // postflop betting between P1 and P2
      e.raiseTo(100); // P1 bets 100
      e.checkCall(); // P2 calls
      final pots = e.computePots();
      expect(pots.length, 2);
      expect(pots[0].amount, 240); // 80 x 3
      expect(pots[0].eligible.length, 3);
      expect(pots[1].amount, 200); // 100 x 2
      expect(pots[1].eligible.map((p) => p.id), [1, 2]);
    });

    test('split pot distributes remainder chips', () {
      final e = GameEngine.start(settings(3, stack: 1000));
      e.checkCall(); // P0 calls 20
      e.raiseTo(45); // P1 raises to 45 (odd pot)
      e.checkCall(); // P2 calls to 45
      e.checkCall(); // P0 calls to 45
      // pot = 135, everyone checks down to the river
      while (e.stage == HandStage.betting && !e.bettingClosed) {
        e.checkCall();
      }
      e.goToShowdown();
      e.toggleWinner(0, 0);
      e.toggleWinner(0, 1);
      e.confirmPot(0);
      final total = e.players[0].stack + e.players[1].stack + e.players[2].stack;
      expect(total, 3000); // chips conserved
      expect(e.players[0].stack, 1000 - 45 + 68);
      expect(e.players[1].stack, 1000 - 45 + 67);
    });
  });

  group('hand transitions', () {
    test('busted player is eliminated, dealer rotates past them', () {
      final e = GameEngine.start(settings(3));
      e.fold();
      e.fold();
      e.confirmPot(0);
      e.players[1].stack = 0; // pretend P1 busted
      expect(e.nextHand(), isTrue);
      expect(e.players[1].eliminated, isTrue);
      expect(e.handsPlayed, 2);
      // dealer moved 0 -> 2 (skipping eliminated 1)? next non-elim from 0 is 2.
      expect(e.dealerIndex, 2);
      // heads-up now: dealer posts SB
      expect(e.players[2].bet, 10);
      expect(e.players[0].bet, 20);
    });

    test('game finishes when one player remains', () {
      final e = GameEngine.start(settings(2));
      e.players[1].stack = 0;
      e.players[1].folded = true;
      expect(e.nextHand(), isFalse);
      expect(e.stage, HandStage.finished);
    });
  });

  group('level timer', () {
    test('tick advances to next level and stops at last', () {
      final e = GameEngine.start(settings(2));
      expect(e.levelTimeRemaining, 60);
      for (var i = 0; i < 60; i++) {
        e.tick();
      }
      expect(e.currentLevelIndex, 1);
      expect(e.levelTimeRemaining, 60);
      for (var i = 0; i < 120; i++) {
        e.tick();
      }
      expect(e.currentLevelIndex, 1);
      expect(e.levelTimeRemaining, 0);
      e.paused = true;
      e.tick();
      expect(e.levelTimeRemaining, 0);
    });
  });

  group('persistence', () {
    test('round-trips through JSON', () {
      final e = GameEngine.start(settings(3, ante: 5));
      e.checkCall();
      final r = GameEngine.fromJson(e.toJson());
      expect(r.pot, e.pot);
      expect(r.currentPlayerIndex, e.currentPlayerIndex);
      expect(r.players[0].stack, e.players[0].stack);
      expect(r.phase, e.phase);
    });
  });
}
