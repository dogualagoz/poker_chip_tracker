import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

class SummaryScreen extends StatelessWidget {
  final GameController controller;

  const SummaryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final e = controller.engine!;
    final standings = [...e.players]..sort((a, b) => b.stack.compareTo(a.stack));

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
          padding: const EdgeInsets.fromLTRB(18, 30, 18, 30),
          children: [
            Center(child: Text(t.summaryTitle, style: serif(28, weight: FontWeight.w800))),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: _StatCard(
                        label: t.handsPlayed, value: fmt(context, e.handsPlayed))),
                const SizedBox(width: 12),
                Expanded(
                    child: _StatCard(
                        label: t.biggestPot,
                        value: fmt(context, e.biggestPot),
                        gold: true)),
              ],
            ),
            const SizedBox(height: 20),
            SectionCard(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: Text(t.finishOrder,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted)),
                  ),
                  for (final (i, p) in standings.indexed)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.divider)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == 0 ? AppColors.gold : AppColors.rankGrey,
                            ),
                            alignment: Alignment.center,
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.onGold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(p.name,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text)),
                          ),
                          Text(fmt(context, p.stack),
                              style: serif(16,
                                  color: p.stack <= 0
                                      ? AppColors.stackRed
                                      : AppColors.goldText)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GoldButton(label: t.newGame, onPressed: controller.newGame),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool gold;

  const _StatCard({required this.label, required this.value, this.gold = false});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.textDim)),
          const SizedBox(height: 4),
          Text(value,
              style: serif(30,
                  weight: FontWeight.w800,
                  color: gold ? AppColors.goldText : AppColors.text)),
        ],
      ),
    );
  }
}
