import 'package:flutter/material.dart';
import 'package:trip_share_app/theme/design_system.dart';

/// Switches the home feed between scheduled (active) and open-date (idle)
/// tours.
class JourneyTypeSelector extends StatelessWidget {
  const JourneyTypeSelector({
    super.key,
    required this.selectedIndex,
    required this.activeCount,
    required this.idleCount,
    required this.onChanged,
  });

  final int selectedIndex;
  final int activeCount;
  final int idleCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DesignColors.secondary,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: selectedIndex == 0
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: DesignColors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              _segment(0, 'Active Tours', activeCount),
              _segment(1, 'Idle Tours', idleCount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segment(int index, String title, int count) {
    final selected = selectedIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => onChanged(index),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$title ($count)',
                style: TextStyle(
                  color: selected
                      ? DesignColors.textPrimary
                      : DesignColors.textSecondary,
                  fontSize: 14.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
