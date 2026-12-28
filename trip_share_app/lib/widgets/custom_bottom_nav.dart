import 'package:flutter/material.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/glass.dart';

/// Compact frosted pill that floats over the page. The current destination
/// expands to show its name; the others are icons with tooltips.
class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCenterTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onCenterTap,
  });

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.chat_bubble_outline_rounded, 'Chats'),
    (Icons.add_road_rounded, 'Offer a ride'),
    (Icons.luggage_outlined, 'Bookings'),
    (Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Align(
        heightFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2E5A3C22),
                  blurRadius: 26,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: FrostedGlass(
              radius: BorderRadius.circular(30),
              sigma: 22,
              padding: const EdgeInsets.all(6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (index, (icon, label)) in _items.indexed)
                    _item(index, icon, label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int index, IconData icon, String label) {
    final selected = currentIndex == index;
    return Semantics(
      button: true,
      selected: selected,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: index == 2 ? onCenterTap : () => onTap(index),
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 13),
            decoration: BoxDecoration(
              color: selected ? DesignColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: selected
                      ? DesignColors.onPrimary
                      : DesignColors.textPrimary,
                ),
                if (selected) ...[
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: DesignColors.onPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
