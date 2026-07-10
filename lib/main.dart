import 'package:flutter/material.dart';

import 'controllers/game_controller.dart';
import 'l10n/app_localizations.dart';
import 'logic/game_engine.dart';
import 'screens/game_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/showdown_screen.dart';
import 'screens/summary_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = GameController();
  await controller.init();
  runApp(PokerChipTrackerApp(controller: controller));
}

class PokerChipTrackerApp extends StatelessWidget {
  final GameController controller;

  const PokerChipTrackerApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RootScreen(controller: controller),
    );
  }
}

class RootScreen extends StatefulWidget {
  final GameController controller;

  const RootScreen({super.key, required this.controller});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOfferResume());
  }

  Future<void> _maybeOfferResume() async {
    final c = widget.controller;
    if (!c.hasSavedGame || c.engine != null || !mounted) return;
    final t = AppLocalizations.of(context)!;
    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(t.resumeTitle, style: const TextStyle(color: AppColors.text)),
        content:
            Text(t.resumeBody, style: const TextStyle(color: AppColors.textMuted)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child:
                  Text(t.discard, style: const TextStyle(color: AppColors.textMuted))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child:
                  Text(t.resume, style: const TextStyle(color: AppColors.goldText))),
        ],
      ),
    );
    if (resume == true) {
      c.resumeSavedGame();
    } else {
      c.discardSavedGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final engine = widget.controller.engine;
        final Widget screen;
        if (engine == null) {
          screen = SetupScreen(key: const ValueKey('setup'), controller: widget.controller);
        } else {
          switch (engine.stage) {
            case HandStage.betting:
              screen = GameScreen(key: const ValueKey('game'), controller: widget.controller);
            case HandStage.showdown:
              screen =
                  ShowdownScreen(key: const ValueKey('showdown'), controller: widget.controller);
            case HandStage.finished:
              screen =
                  SummaryScreen(key: const ValueKey('summary'), controller: widget.controller);
          }
        }
        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: screen,
          ),
        );
      },
    );
  }
}
