import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../logic/game_engine.dart';
import '../models/game_settings.dart';

const kMaxPlayers = 6;

/// App-level state: setup settings, the running engine, the level timer and
/// persistence. Screens only read from here and call the mutators.
class GameController extends ChangeNotifier {
  static const _kGameKey = 'saved_game_v1';
  static const _kSettingsKey = 'saved_settings_v1';

  GameSettings settings = GameSettings.defaults();
  GameEngine? engine;
  int? selectedSeatIndex; // setup seat-swap selection
  Timer? _timer;
  SharedPreferences? _prefs;

  bool get hasSavedGame => _prefs?.getString(_kGameKey) != null;

  /// Wakelock is best-effort: unavailable in tests and on some platforms.
  void _setWakelock(bool on) {
    Future(() => WakelockPlus.toggle(enable: on)).catchError((_) {});
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final savedSettings = _prefs!.getString(_kSettingsKey);
    if (savedSettings != null) {
      try {
        settings =
            GameSettings.fromJson(jsonDecode(savedSettings) as Map<String, dynamic>);
      } catch (_) {}
    }
    notifyListeners();
  }

  /// Restores a previously saved in-progress game.
  bool resumeSavedGame() {
    final raw = _prefs?.getString(_kGameKey);
    if (raw == null) return false;
    try {
      engine = GameEngine.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      _prefs?.remove(_kGameKey);
      return false;
    }
    engine!.paused = true; // resume paused so the clock doesn't jump
    _startTimer();
    _setWakelock(true);
    notifyListeners();
    return true;
  }

  void discardSavedGame() {
    _prefs?.remove(_kGameKey);
    notifyListeners();
  }

  // ---------- setup ----------

  void addPlayer(String defaultName) {
    if (settings.playerNames.length >= kMaxPlayers) return;
    settings.playerNames.add(defaultName);
    _saveSettings();
    notifyListeners();
  }

  void removePlayer(int index) {
    settings.playerNames.removeAt(index);
    if (selectedSeatIndex != null &&
        selectedSeatIndex! >= settings.playerNames.length) {
      selectedSeatIndex = null;
    }
    _saveSettings();
    notifyListeners();
  }

  void renamePlayer(int index, String name) {
    settings.playerNames[index] = name;
    _saveSettings();
  }

  void tapSeat(int index) {
    if (selectedSeatIndex == null) {
      selectedSeatIndex = index;
    } else if (selectedSeatIndex == index) {
      selectedSeatIndex = null;
    } else {
      final names = settings.playerNames;
      final tmp = names[index];
      names[index] = names[selectedSeatIndex!];
      names[selectedSeatIndex!] = tmp;
      selectedSeatIndex = null;
      _saveSettings();
    }
    notifyListeners();
  }

  void setStartingStack(int value) {
    settings.startingStack = value < 1 ? 1 : value;
    _saveSettings();
    notifyListeners();
  }

  void addBlindLevel() {
    settings.blindLevels.add(settings.blindLevels.last.doubled());
    _saveSettings();
    notifyListeners();
  }

  void removeBlindLevel(int index) {
    if (settings.blindLevels.length <= 1) return;
    settings.blindLevels.removeAt(index);
    _saveSettings();
    notifyListeners();
  }

  void updateBlindLevel(int index, {int? sb, int? bb, int? ante, int? minutes}) {
    final l = settings.blindLevels[index];
    if (sb != null) l.sb = sb < 0 ? 0 : sb;
    if (bb != null) l.bb = bb < 0 ? 0 : bb;
    if (ante != null) l.ante = ante < 0 ? 0 : ante;
    if (minutes != null) l.durationMinutes = minutes < 1 ? 1 : minutes;
    _saveSettings();
  }

  bool get canStart =>
      settings.playerNames.length >= 2 && settings.startingStack > 0;

  void startGame(String Function(int) fallbackName) {
    if (!canStart) return;
    for (var i = 0; i < settings.playerNames.length; i++) {
      if (settings.playerNames[i].trim().isEmpty) {
        settings.playerNames[i] = fallbackName(i + 1);
      }
    }
    engine = GameEngine.start(settings);
    selectedSeatIndex = null;
    _saveSettings();
    _saveGame();
    _startTimer();
    _setWakelock(true);
    notifyListeners();
  }

  // ---------- game actions (wrap engine + persist + notify) ----------

  void _mutate(void Function(GameEngine e) fn) {
    final e = engine;
    if (e == null) return;
    fn(e);
    _saveGame();
    notifyListeners();
  }

  void fold() => _mutate((e) => e.fold());
  void checkCall() => _mutate((e) => e.checkCall());
  void allIn() => _mutate((e) => e.allIn());
  void raiseTo(int amount) => _mutate((e) => e.raiseTo(amount));
  void goToShowdown() => _mutate((e) => e.goToShowdown());
  void toggleWinner(int potIndex, int playerId) =>
      _mutate((e) => e.toggleWinner(potIndex, playerId));
  void confirmPot(int potIndex) => _mutate((e) => e.confirmPot(potIndex));
  void togglePause() => _mutate((e) => e.paused = !e.paused);

  void nextHand() => _mutate((e) {
        if (!e.nextHand()) _onGameFinished();
      });

  void endGame() => _mutate((e) {
        e.endGame();
        _onGameFinished();
      });

  void _onGameFinished() {
    _timer?.cancel();
    _prefs?.remove(_kGameKey);
    _setWakelock(false);
  }

  /// Back to setup, keeping the last-used settings.
  void newGame() {
    _timer?.cancel();
    engine = null;
    _prefs?.remove(_kGameKey);
    _setWakelock(false);
    notifyListeners();
  }

  // ---------- timer & persistence ----------

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final e = engine;
      if (e == null || e.stage == HandStage.finished || e.paused) return;
      e.tick();
      if (e.levelTimeRemaining % 15 == 0) _saveGame();
      notifyListeners();
    });
  }

  void _saveGame() {
    final e = engine;
    if (e == null || e.stage == HandStage.finished) return;
    _prefs?.setString(_kGameKey, jsonEncode(e.toJson()));
  }

  void _saveSettings() =>
      _prefs?.setString(_kSettingsKey, jsonEncode(settings.toJson()));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
