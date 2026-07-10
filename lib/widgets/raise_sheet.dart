import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

/// Bottom sheet to pick a raise-to amount. Pops with the chosen int, or null.
Future<int?> showRaiseSheet(
  BuildContext context, {
  required int min,
  required int max,
  required int pot,
  required int bb,
}) =>
    showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _RaiseSheet(min: min, max: max, pot: pot, bb: bb),
    );

class _RaiseSheet extends StatefulWidget {
  final int min;
  final int max;
  final int pot;
  final int bb;

  const _RaiseSheet(
      {required this.min, required this.max, required this.pot, required this.bb});

  @override
  State<_RaiseSheet> createState() => _RaiseSheetState();
}

class _RaiseSheetState extends State<_RaiseSheet> {
  late int amount = widget.min;
  late final TextEditingController _manual =
      TextEditingController(text: widget.min.toString());

  void _set(int v) {
    setState(() => amount = v.clamp(widget.min, widget.max).toInt());
    _manual.text = amount.toString();
  }

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final quick = <(String, int)>[
      (t.quickMin, widget.min),
      ('2BB', widget.bb * 2),
      ('2.5BB', (widget.bb * 2.5).round()),
      ('3BB', widget.bb * 3),
      (t.quickPot, widget.pot),
    ];

    return Container(
      padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: 26 + MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Color(0xFF06170A),
        border: Border(top: BorderSide(color: AppColors.goldFaint, width: 2)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.raiseAmountTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Text(fmt(context, amount),
              textAlign: TextAlign.center,
              style: serif(38, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          Slider(
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            value: amount.toDouble().clamp(widget.min.toDouble(), widget.max.toDouble()),
            onChanged: widget.max > widget.min
                ? (v) => _set(v.round())
                : null,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (i, q) in quick.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _set(q.$2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.chipDark,
                        border: Border.all(color: AppColors.chipDarkBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(q.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(t.manualEntry,
                  style: const TextStyle(fontSize: 13, color: AppColors.textDim)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _manual,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text),
                  decoration: _inputDecoration(),
                  onChanged: (v) =>
                      setState(() => amount = (int.tryParse(v) ?? widget.min)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GoldButton(
            label: t.confirmAction,
            fontSize: 17,
            padding: const EdgeInsets.symmetric(vertical: 16),
            onPressed: () => Navigator.of(context)
                .pop(amount.clamp(widget.min, widget.max).toInt()),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration() => InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.all(10),
        filled: true,
        fillColor: AppColors.inputBg,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
      );
}
