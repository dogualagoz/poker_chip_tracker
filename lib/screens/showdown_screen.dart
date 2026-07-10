import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

class ShowdownScreen extends StatelessWidget {
  final GameController controller;

  const ShowdownScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final e = controller.engine!;
    final pots = e.showdownPots;

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -1),
          radius: 1.4,
          colors: [AppColors.felt, AppColors.bgDeep],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
          children: [
            Center(child: Text(t.showdownTitle, style: serif(26, weight: FontWeight.w800))),
            Center(
                child: Text(t.showdownSubtitle,
                    style: const TextStyle(fontSize: 13, color: AppColors.textDim))),
            const SizedBox(height: 18),
            for (var i = 0; i < pots.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              _PotCard(controller: controller, potIndex: i, t: t),
            ],
            const SizedBox(height: 20),
            GoldButton(
              label: t.nextHand,
              onPressed: e.allPotsConfirmed ? controller.nextHand : null,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _confirmEndGame(context, t),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.btnDark,
                  border: Border.all(color: AppColors.btnDarkBorder),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(t.endGame,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmEndGame(BuildContext context, AppLocalizations t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(t.endGameConfirmTitle, style: const TextStyle(color: AppColors.text)),
        content: Text(t.endGameConfirmBody,
            style: const TextStyle(color: AppColors.textMuted)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel, style: const TextStyle(color: AppColors.textMuted))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.endGame, style: const TextStyle(color: AppColors.goldText))),
        ],
      ),
    );
    if (yes == true) controller.endGame();
  }
}

class _PotCard extends StatelessWidget {
  final GameController controller;
  final int potIndex;
  final AppLocalizations t;

  const _PotCard(
      {required this.controller, required this.potIndex, required this.t});

  @override
  Widget build(BuildContext context) {
    final e = controller.engine!;
    final pot = e.showdownPots[potIndex];
    final winners = e.showdownWinners[potIndex] ?? const <int>[];
    final confirmed = e.confirmedPots.contains(potIndex);
    final title = e.showdownPots.length > 1
        ? (potIndex == 0 ? t.mainPot : t.sidePot(potIndex))
        : t.mainPot;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
              Text(fmt(context, pot.amount), style: serif(22, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in pot.eligible)
                _CandidateChip(
                  name: p.name,
                  selected: winners.contains(p.id),
                  confirmed: confirmed,
                  onTap: () => controller.toggleWinner(potIndex, p.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: confirmed || winners.isEmpty
                ? null
                : () => controller.confirmPot(potIndex),
            child: Opacity(
              opacity: confirmed || winners.isEmpty ? 0.6 : 1,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color:
                      confirmed ? AppColors.confirmedBg : AppColors.goldGradBottom,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  confirmed ? t.distributed : t.confirmWinner,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: confirmed ? AppColors.textMuted : AppColors.onGold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateChip extends StatelessWidget {
  final String name;
  final bool selected;
  final bool confirmed;
  final VoidCallback onTap;

  const _CandidateChip(
      {required this.name,
      required this.selected,
      required this.confirmed,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: confirmed ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : AppColors.chipDark,
          border: Border.all(
              color: selected ? AppColors.goldBright : AppColors.chipDarkBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          name,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.onGold : AppColors.text),
        ),
      ),
    );
  }
}
