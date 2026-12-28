import 'package:flutter/material.dart';
import 'package:trip_share_app/models/tour_filters.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/glass.dart';

const Map<String, IconData> tourCategories = {
  'All': Icons.grid_view_rounded,
  'Community Ride': Icons.route_rounded,
  'Safari': Icons.pets_rounded,
  'Beach': Icons.beach_access_rounded,
  'Camping': Icons.cabin_rounded,
  'Hiking / Trekking': Icons.terrain_rounded,
  'Cultural / City tours': Icons.location_city_rounded,
  'Adventure': Icons.kayaking_rounded,
};

/// Selectable glass chip shared by the home feed and the filter sheet.
class GlassChoice extends StatelessWidget {
  const GlassChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DesignColors.onPrimary : DesignColors.textPrimary;
    final radius = BorderRadius.circular(22);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? DesignColors.primaryDark : DesignColors.surface,
            borderRadius: radius,
            border: Border.all(
              color: selected ? Colors.transparent : DesignColors.divider,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? DesignColors.onPrimary
                          : DesignColors.primary,
                    ),
                    const SizedBox(width: 7),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the filters and resolves to the new choices, or null if dismissed.
Future<TourFilters?> showTourFilterSheet(
  BuildContext context,
  TourFilters current,
) {
  return showModalBottomSheet<TourFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TourFilterSheet(initial: current),
  );
}

class TourFilterSheet extends StatefulWidget {
  const TourFilterSheet({super.key, required this.initial});

  final TourFilters initial;

  @override
  State<TourFilterSheet> createState() => _TourFilterSheetState();
}

class _TourFilterSheetState extends State<TourFilterSheet> {
  late TourFilters _filters = widget.initial;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => FrostedGlass(
        radius: const BorderRadius.vertical(top: Radius.circular(30)),
        tint: const Color(0xF2FAF6F2),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: DesignColors.divider,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 12, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Filters', style: AppTypography.title),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _filters = const TourFilters()),
                    child: const Text('Reset all'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
                children: [
                  _group(
                    'Activity',
                    {for (final name in tourCategories.keys) name: name},
                    _filters.category,
                    'All',
                    (value) => _filters.copyWith(category: value),
                    icons: tourCategories,
                  ),
                  _group(
                    'Starting from',
                    const {
                      'Ella': 'Ella',
                      'Yala': 'Yala',
                      'Udawalawe': 'Udawalawe',
                      'Mirissa': 'Mirissa',
                      'Kandy': 'Kandy',
                    },
                    _filters.location,
                    '',
                    (value) => _filters.copyWith(location: value),
                  ),
                  _group(
                    'Duration',
                    const {
                      'Half-day': 'Half-day',
                      'Full-day': 'Full-day',
                      '2-3 days': '2-3 days',
                      'Custom': 'Custom',
                    },
                    _filters.duration,
                    '',
                    (value) => _filters.copyWith(duration: value),
                  ),
                  _group(
                    'Price',
                    const {
                      'Any': 'Any',
                      'Budget': 'Budget',
                      'Under50': r'Under $50',
                      '50-200': r'$50-$200',
                      'Premium': 'Premium',
                    },
                    _filters.priceBucket,
                    'Any',
                    (value) => _filters.copyWith(priceBucket: value),
                  ),
                  _group(
                    'Availability',
                    const {
                      'Any': 'Any',
                      'Available': 'Available',
                      'Limited': 'Limited',
                      'FullyBooked': 'Fully booked',
                    },
                    _filters.availability,
                    'Any',
                    (value) => _filters.copyWith(availability: value),
                  ),
                  Text(
                    _filters.minRating == 0
                        ? 'Minimum rating: any'
                        : 'Minimum rating: ${_filters.minRating.toStringAsFixed(0)}',
                    style: AppTypography.subtitle,
                  ),
                  Slider(
                    value: _filters.minRating,
                    max: 5,
                    divisions: 5,
                    onChanged: (value) => setState(
                      () => _filters = _filters.copyWith(minRating: value),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GlassButton(
                      label: 'Show tours',
                      onPressed: () => Navigator.of(context).pop(_filters),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One row of choices. Tapping the selected choice returns to [cleared].
  Widget _group(
    String title,
    Map<String, String> options,
    String selected,
    String cleared,
    TourFilters Function(String value) update, {
    Map<String, IconData> icons = const {},
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.subtitle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                GlassChoice(
                  label: value,
                  icon: icons[key],
                  selected: key == selected,
                  onTap: () => setState(
                    () => _filters = update(key == selected ? cleared : key),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
