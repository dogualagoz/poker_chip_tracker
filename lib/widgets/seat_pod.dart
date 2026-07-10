import 'package:flutter/material.dart';

import '../format.dart';
import '../l10n/app_localizations.dart';
import '../models/player.dart';
import '../theme.dart';

/// One player's pod around the game table: avatar, name, stack, dealer chip
/// and last-action badge. The active player's pod pulses with a gold glow.
class SeatPod extends StatefulWidget {
  final Player player;
  final bool isActive;
  final bool isDealer;
  final int stack;

  const SeatPod({
    super.key,
    required this.player,
    required this.isActive,
    required this.isDealer,
    required this.stack,
  });

  @override
  State<SeatPod> createState() => _SeatPodState();
}

class _SeatPodState extends State<SeatPod> with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _glow.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(SeatPod oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_glow.isAnimating) {
      _glow.repeat(reverse: true);
    } else if (!widget.isActive && _glow.isAnimating) {
      _glow.stop();
      _glow.value = 0;
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  (String, Color, Color)? _actionBadge(AppLocalizations t) {
    switch (widget.player.lastAction) {
      case PlayerAction.fold:
        return (t.actionFold, AppColors.redBg, AppColors.redFg);
      case PlayerAction.check:
        return (t.actionCheck, AppColors.tealBg, AppColors.tealFg);
      case PlayerAction.call:
        return (t.actionCall, AppColors.tealBg, AppColors.tealFg);
      case PlayerAction.raise:
        return (t.actionRaise, AppColors.orangeBottom, AppColors.onGold);
      case PlayerAction.allIn:
        return (t.actionAllIn, AppColors.allinBorder, AppColors.onGold);
      case PlayerAction.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    final t = AppLocalizations.of(context)!;
    final badge = _actionBadge(t);
    final dimmed = p.folded || p.eliminated;

    return AnimatedBuilder(
      animation: _glow,
      builder: (context, child) {
        final g = widget.isActive ? 0.45 + 0.45 * _glow.value : 0.0;
        return Opacity(
          opacity: dimmed ? 0.4 : 1,
          child: Container(
            width: 84,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                width: 2,
                color: widget.isActive ? AppColors.gold : Colors.transparent,
              ),
              boxShadow: widget.isActive
                  ? [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: g),
                        blurRadius: 12 + 12 * _glow.value,
                        spreadRadius: 1 + 2 * _glow.value,
                      ),
                    ]
                  : null,
            ),
            child: child,
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.folded ? AppColors.avatarFolded : AppColors.avatarGold,
                ),
                alignment: Alignment.center,
                child: Text(
                  initialOf(p.name),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.onGold),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
              Text(fmt(context, widget.stack), style: serif(14)),
            ],
          ),
          if (widget.isDealer)
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dealerBg,
                  border: Border.all(color: AppColors.felt, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text('D',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.dealerText)),
              ),
            ),
          if (badge != null)
            Positioned(
              bottom: -12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badge.$2,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge.$1,
                    style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w800, color: badge.$3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
