// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Poker Chip Tracker';

  @override
  String get setupTitle => 'Set Up the Table';

  @override
  String get setupSubtitle =>
      'Configure players, starting stack and blind structure';

  @override
  String playersHeader(int count, int max) {
    return 'Players ($count/$max)';
  }

  @override
  String get addPlayer => '+ Add';

  @override
  String get playerNameHint => 'Player name';

  @override
  String defaultPlayerName(int n) {
    return 'Player $n';
  }

  @override
  String get startingStack => 'Starting Stack';

  @override
  String get chipsPerPlayer => 'chips / player';

  @override
  String get blindStructure => 'Blind Structure';

  @override
  String get addLevel => '+ Level';

  @override
  String get colSb => 'SB';

  @override
  String get colBb => 'BB';

  @override
  String get colAnte => 'ANTE';

  @override
  String get colMinutes => 'MIN';

  @override
  String get seating => 'Table Seating';

  @override
  String get seatingHint => 'Tap two seats to swap them';

  @override
  String get startGame => 'Start Game';

  @override
  String levelLabel(int n) {
    return 'LEVEL $n';
  }

  @override
  String get potLabel => 'POT';

  @override
  String get phasePreflop => 'Preflop';

  @override
  String get phaseFlop => 'Flop';

  @override
  String get phaseTurn => 'Turn';

  @override
  String get phaseRiver => 'River';

  @override
  String get turnOf => 'Turn:';

  @override
  String toCall(String amount) {
    return ' · $amount to call';
  }

  @override
  String get fold => 'Fold';

  @override
  String get check => 'Check';

  @override
  String call(String amount) {
    return 'Call $amount';
  }

  @override
  String get raise => 'Raise';

  @override
  String get allIn => 'All-in';

  @override
  String get goToShowdown => 'Go to Showdown';

  @override
  String get raiseAmountTitle => 'RAISE AMOUNT';

  @override
  String get manualEntry => 'Manual:';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get quickMin => 'Min';

  @override
  String get quickPot => 'Pot';

  @override
  String get actionFold => 'Fold';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionCall => 'Call';

  @override
  String get actionRaise => 'Raise';

  @override
  String get actionAllIn => 'All-in';

  @override
  String get showdownTitle => 'Showdown';

  @override
  String get showdownSubtitle => 'Pick the winner for each pot';

  @override
  String get mainPot => 'Main Pot';

  @override
  String sidePot(int n) {
    return 'Side Pot $n';
  }

  @override
  String get confirmWinner => 'Confirm Winner';

  @override
  String get distributed => 'Distributed ✓';

  @override
  String get nextHand => 'Next Hand';

  @override
  String get endGame => 'End Game';

  @override
  String get summaryTitle => 'Game Summary';

  @override
  String get handsPlayed => 'HANDS PLAYED';

  @override
  String get biggestPot => 'BIGGEST POT';

  @override
  String get finishOrder => 'FINAL STANDINGS';

  @override
  String get newGame => 'New Game';

  @override
  String get resumeTitle => 'Game in progress';

  @override
  String get resumeBody => 'A saved game was found. Do you want to resume?';

  @override
  String get resume => 'Resume';

  @override
  String get discard => 'Start Fresh';

  @override
  String get endGameConfirmTitle => 'End the game?';

  @override
  String get endGameConfirmBody =>
      'This will take you to the summary screen. Are you sure?';

  @override
  String get cancel => 'Cancel';
}
