import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/game_controller.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/poker_table.dart';

class SetupScreen extends StatelessWidget {
  final GameController controller;

  const SetupScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final s = controller.settings;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          Text(t.setupTitle,
              style: serif(26, weight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(t.setupSubtitle,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 22),

          // Players
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t.playersHeader(s.playerNames.length, kMaxPlayers),
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    _SmallGoldButton(
                      label: t.addPlayer,
                      enabled: s.playerNames.length < kMaxPlayers,
                      onTap: () => controller.addPlayer(
                          t.defaultPlayerName(s.playerNames.length + 1)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < s.playerNames.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _PlayerRow(
                    key: ValueKey('p$i-${s.playerNames[i]}'),
                    index: i,
                    name: s.playerNames[i],
                    hint: t.playerNameHint,
                    controller: controller,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Starting stack
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.startingStack,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _NumberField(
                        key: ValueKey('stack-${s.startingStack}'),
                        value: s.startingStack,
                        big: true,
                        onChanged: controller.setStartingStack,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(t.chipsPerPlayer,
                        style: const TextStyle(fontSize: 13, color: AppColors.textDim)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Blind structure
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t.blindStructure,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    _SmallGoldButton(
                        label: t.addLevel,
                        enabled: true,
                        onTap: controller.addBlindLevel),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const SizedBox(width: 22),
                    for (final h in [t.colSb, t.colBb, t.colAnte, t.colMinutes])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Text(h,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textFaint)),
                        ),
                      ),
                    const SizedBox(width: 26),
                  ],
                ),
                for (var i = 0; i < s.blindLevels.length; i++) ...[
                  const SizedBox(height: 6),
                  _BlindRow(
                    key: ValueKey(
                        'b$i-${s.blindLevels[i].sb}-${s.blindLevels[i].bb}-${s.blindLevels[i].ante}-${s.blindLevels[i].durationMinutes}-${s.blindLevels.length}'),
                    index: i,
                    controller: controller,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Seating
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.seating,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text)),
                const SizedBox(height: 4),
                Text(t.seatingHint,
                    style: const TextStyle(fontSize: 12, color: AppColors.textDim)),
                const SizedBox(height: 8),
                SizedBox(height: 170, child: _SeatingPreview(controller: controller)),
              ],
            ),
          ),
          const SizedBox(height: 22),

          GoldButton(
            label: t.startGame,
            fontSize: 18,
            onPressed: controller.canStart
                ? () => controller.startGame((n) => t.defaultPlayerName(n))
                : null,
          ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final int index;
  final String name;
  final String hint;
  final GameController controller;

  const _PlayerRow(
      {super.key,
      required this.index,
      required this.name,
      required this.hint,
      required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceBorder,
            border: Border.all(color: AppColors.goldFaint),
          ),
          alignment: Alignment.center,
          child: Text(initialOf(name),
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.goldText)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            initialValue: name,
            onChanged: (v) => controller.renamePlayer(index, v),
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text),
            decoration: fieldDecoration(hint: hint),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => controller.removePlayer(index),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.redBtnBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Text('×',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.redBtnFg)),
          ),
        ),
      ],
    );
  }
}

class _BlindRow extends StatelessWidget {
  final int index;
  final GameController controller;

  const _BlindRow({super.key, required this.index, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l = controller.settings.blindLevels[index];
    return Row(
      children: [
        SizedBox(
          width: 22,
          child: Text('${index + 1}',
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
        ),
        for (final (value, apply) in <(int, void Function(int))>[
          (l.sb, (v) => controller.updateBlindLevel(index, sb: v)),
          (l.bb, (v) => controller.updateBlindLevel(index, bb: v)),
          (l.ante, (v) => controller.updateBlindLevel(index, ante: v)),
          (l.durationMinutes, (v) => controller.updateBlindLevel(index, minutes: v)),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _NumberField(value: value, onChanged: apply, compact: true),
            ),
          ),
        GestureDetector(
          onTap: () => controller.removeBlindLevel(index),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.redBtnBg,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text('×',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.redBtnFg)),
          ),
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  final int value;
  final void Function(int) onChanged;
  final bool compact;
  final bool big;

  const _NumberField(
      {super.key,
      required this.value,
      required this.onChanged,
      this.compact = false,
      this.big = false});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value.toString(),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: compact ? TextAlign.center : TextAlign.start,
      style: big
          ? serif(22)
          : const TextStyle(fontSize: 13, color: AppColors.text),
      decoration: fieldDecoration(compact: compact),
      onChanged: (v) {
        final n = int.tryParse(v);
        if (n != null) onChanged(n);
      },
    );
  }
}

InputDecoration fieldDecoration({String? hint, bool compact = false}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textFaint),
      isDense: true,
      contentPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 4, vertical: 8)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      filled: true,
      fillColor: AppColors.inputBg,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 8 : 10),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 8 : 10),
        borderSide: const BorderSide(color: AppColors.gold),
      ),
    );

class _SeatingPreview extends StatelessWidget {
  final GameController controller;

  const _SeatingPreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    final names = controller.settings.playerNames;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            Positioned.fill(
              left: w * 0.08,
              right: w * 0.08,
              top: h * 0.08,
              bottom: h * 0.08,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h / 2)),
                  color: AppColors.felt,
                  border: Border.all(
                      color: AppColors.tableRim.withValues(alpha: 0.6), width: 3),
                ),
              ),
            ),
            for (var i = 0; i < names.length; i++)
              Positioned(
                left: PokerTable.seatFraction(i, names.length).dx * w,
                top: PokerTable.seatFraction(i, names.length).dy * h,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, -0.5),
                  child: GestureDetector(
                    onTap: () => controller.tapSeat(i),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: controller.selectedSeatIndex == i
                            ? AppColors.seatSelected
                            : AppColors.avatarGold,
                        border: Border.all(
                            width: 2,
                            color: controller.selectedSeatIndex == i
                                ? AppColors.seatSelectedBorder
                                : AppColors.seatBorder),
                      ),
                      alignment: Alignment.center,
                      child: Text(initialOf(names[i]),
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onGold)),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SmallGoldButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _SmallGoldButton(
      {required this.label, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.onGold)),
        ),
      ),
    );
  }
}
