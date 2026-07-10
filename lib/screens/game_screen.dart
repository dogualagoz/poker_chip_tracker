import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/poker_table.dart';
import '../widgets/raise_sheet.dart';

class GameScreen extends StatelessWidget {
  final GameController controller;

  const GameScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final e = controller.engine!;
    final lvl = e.level;
    final active = e.activePlayer;
    final callAmt = e.callAmount;
    final min = e.levelTimeRemaining ~/ 60;
    final sec = e.levelTimeRemaining % 60;

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.3,
          colors: [AppColors.feltLight, AppColors.bgDeep],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Blind level + timer pills
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Pill(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.levelLabel(e.currentLevelIndex + 1),
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldText)),
                        Container(
                            width: 1,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: AppColors.goldFaint),
                        Text(
                            '${lvl.sb}/${lvl.bb}${lvl.ante > 0 ? ' +${lvl.ante}' : ''}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: controller.togglePause,
                    child: _Pill(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                              '${min < 10 ? '0' : ''}$min:${sec < 10 ? '0' : ''}$sec',
                              style: serif(16)),
                          const SizedBox(width: 6),
                          Icon(e.paused ? Icons.play_arrow : Icons.pause,
                              size: 15, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Table
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
                child: PokerTable(engine: e),
              ),
            ),

            // Action panel
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              decoration: const BoxDecoration(
                color: AppColors.panelBg,
                border: Border(top: BorderSide(color: AppColors.panelBorder)),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x59000000),
                      blurRadius: 30,
                      offset: Offset(0, -10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text.rich(
                    TextSpan(
                      text: '${t.turnOf} ',
                      style:
                          const TextStyle(fontSize: 14, color: AppColors.textMuted),
                      children: [
                        TextSpan(
                            text: active?.name ?? '—',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldText)),
                        if (active != null && callAmt > 0)
                          TextSpan(
                              text: t.toCall(fmt(context, callAmt)),
                              style:
                                  const TextStyle(color: AppColors.textDim)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (!e.bettingClosed && active != null) ...[
                    Row(children: [
                      Expanded(
                        child: _ActionButton(
                          label: t.fold,
                          bg: AppColors.redBg,
                          fg: AppColors.redFg,
                          border: AppColors.redBorder.withValues(alpha: 0.6),
                          onTap: controller.fold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          label: callAmt > 0
                              ? t.call(fmt(context, callAmt))
                              : t.check,
                          bg: AppColors.tealBg,
                          fg: AppColors.tealFg,
                          border: AppColors.tealBorder.withValues(alpha: 0.6),
                          onTap: controller.checkCall,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: _ActionButton(
                          label: t.raise,
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.orangeTop, AppColors.orangeBottom],
                          ),
                          fg: AppColors.onGold,
                          onTap: e.canRaise
                              ? () async {
                                  final amount = await showRaiseSheet(
                                    context,
                                    min: e.minRaiseTo,
                                    max: e.maxRaiseTo,
                                    pot: e.pot,
                                    bb: lvl.bb,
                                  );
                                  if (amount != null) controller.raiseTo(amount);
                                }
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          label: t.allIn,
                          bg: AppColors.allinBg,
                          fg: AppColors.allinText,
                          border: AppColors.allinBorder,
                          borderWidth: 2,
                          onTap: controller.allIn,
                        ),
                      ),
                    ]),
                  ] else
                    GoldButton(
                        label: t.goToShowdown,
                        onPressed: controller.goToShowdown),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final Widget child;
  const _Pill({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.9),
          border: Border.all(color: AppColors.goldFaint.withValues(alpha: 0.7)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color? bg;
  final Gradient? gradient;
  final Color fg;
  final Color? border;
  final double borderWidth;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.label,
    required this.fg,
    required this.onTap,
    this.bg,
    this.gradient,
    this.border,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
          decoration: BoxDecoration(
            color: bg,
            gradient: gradient,
            border: border != null
                ? Border.all(color: border!, width: borderWidth)
                : null,
            borderRadius: BorderRadius.circular(16),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: fg)),
          ),
        ),
      ),
    );
  }
}
