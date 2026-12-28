import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/utils/formatters.dart';
import 'package:trip_share_app/widgets/glass.dart';

/// Home feed card: a large photo with the title and tags on it, and the
/// details a traveller needs to decide underneath.
class PremiumTourCard extends StatelessWidget {
  const PremiumTourCard({
    super.key,
    required this.tour,
    required this.onTap,
    required this.onShare,
  });

  final Tour tour;
  final VoidCallback onTap;
  final VoidCallback onShare;

  /// Idle tours are templates: the traveller picks the date when booking.
  bool get _hasFixedDate =>
      tour.sourceIdleTourId.isNotEmpty || tour.isCommunityRide;

  bool get _isLimited => tour.canBook && tour.remainingSeats <= 2;

  String get _host => tour.isCommunityRide && tour.hostName.isNotEmpty
      ? tour.hostName
      : tour.operatorName;

  List<String> get _perks => [
    if (tour.vehicleType.isNotEmpty) tour.vehicleType,
    if (tour.hasAirConditioning) 'Air conditioned',
    if (tour.luggageAvailable) 'Luggage space',
    ...tour.whatsIncluded,
    if (tour.whatsIncluded.isEmpty) ...tour.tourFeatures,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x145A3C22),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: DesignColors.surface,
        borderRadius: BorderRadius.circular(30),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(23),
                  child: _buildPhoto(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: _buildDetails(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final (String status, IconData icon) = switch (tour) {
      _ when !tour.canBook => ('Fully booked', Icons.lock_rounded),
      _ when !_hasFixedDate => ('Pick your date', Icons.edit_calendar_rounded),
      _ when _isLimited => ('Almost full', Icons.local_fire_department_rounded),
      _ => ('Open to join', Icons.bolt_rounded),
    };
    final category = tour.isCommunityRide ? 'Community Ride' : tour.category;

    return Stack(
      children: [
        Positioned.fill(child: _TourPhoto(tour: tour)),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: DesignColors.photoScrim),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GlassIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Share tour',
                  onPressed: onShare,
                ),
              ),
              const SizedBox(height: 112),
              Text(
                tour.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1.15,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_host.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  tour.isCommunityRide ? 'Hosted by $_host' : 'By $_host',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 13.5,
                  ),
                ),
              ],
              const SizedBox(height: 11),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  GlassPill(label: status, icon: icon, onPhoto: true),
                  if (category.isNotEmpty)
                    GlassPill(label: category, onPhoto: true),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetails() {
    final perks = _perks;
    final deadline = tour.lastJoiningTime;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RouteLine(tour: tour),
        const SizedBox(height: 14),
        const Divider(height: 1),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Fact(
                icon: Icons.calendar_month_rounded,
                label: 'Date',
                value: _hasFixedDate
                    ? formatShortDate(tour.startDate)
                    : 'You choose',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Fact(
                icon: Icons.event_seat_rounded,
                label: 'Seats',
                value: tour.canBook
                    ? '${tour.remainingSeats} of ${tour.totalSeats} left'
                    : 'None left',
                valueColor: _isLimited || !tour.canBook
                    ? DesignColors.accentSecondary
                    : null,
              ),
            ),
          ],
        ),
        if (_hasFixedDate && tour.totalSeats > 0) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 5,
              value: (1 - tour.remainingSeats / tour.totalSeats).clamp(0, 1),
              backgroundColor: DesignColors.divider,
              color: _isLimited || !tour.canBook
                  ? DesignColors.accentSecondary
                  : DesignColors.primary,
            ),
          ),
        ],
        if (_hasFixedDate && tour.canBook && deadline != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.hourglass_bottom_rounded,
                size: 15,
                color: DesignColors.accentSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Book by ${formatShortDate(deadline)}, ${formatClock(deadline)}',
                  style: const TextStyle(
                    color: DesignColors.accentSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (perks.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final perk in perks.take(3))
                GlassPill(
                  label: perk,
                  icon: Icons.check_rounded,
                  color: DesignColors.primary,
                ),
              if (perks.length > 3)
                GlassPill(
                  label: '+${perks.length - 3} more',
                  color: DesignColors.textSecondary,
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildPrice()),
            const SizedBox(width: 10),
            GlassButton(label: 'View tour', onPressed: onTap),
          ],
        ),
      ],
    );
  }

  Widget _buildPrice() {
    final caption = tour.isFixedTourPricing
        ? 'whole tour · ${formatRupees(tour.currentPassengerPrice)} each now'
        : tour.isCommunityRide
        ? 'per passenger'
        : 'per person';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatRupees(tour.fullTourPrice),
            style: const TextStyle(
              color: DesignColors.textPrimary,
              fontSize: 23,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: DesignColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

/// Start and end of the trip with their times, joined by a dotted line.
class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.tour});

  final Tour tour;

  @override
  Widget build(BuildContext context) {
    final hasEnd = tour.endLocation.isNotEmpty || tour.endTime.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _stop(
            tour.startLocation.isEmpty ? 'Sri Lanka' : tour.startLocation,
            'Departs ${formatClock(tour.startDate)}',
            CrossAxisAlignment.start,
          ),
        ),
        if (hasEnd) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 1, 10, 0),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: DesignColors.primary,
            ),
          ),
          Expanded(
            child: _stop(
              tour.endLocation.isEmpty ? 'Finish' : tour.endLocation,
              tour.endTime.isEmpty ? 'Drop-off' : 'Ends ${tour.endTime}',
              CrossAxisAlignment.end,
            ),
          ),
        ],
      ],
    );
  }

  Widget _stop(String place, String time, CrossAxisAlignment alignment) {
    final textAlign = alignment == CrossAxisAlignment.end
        ? TextAlign.end
        : TextAlign.start;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          place,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: const TextStyle(
            color: DesignColors.textPrimary,
            fontSize: 15,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          time,
          textAlign: textAlign,
          style: const TextStyle(
            color: DesignColors.textSecondary,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlassIconTile(icon, size: 36),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: DesignColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueColor ?? DesignColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TourPhoto extends StatelessWidget {
  const _TourPhoto({required this.tour});

  final Tour tour;

  @override
  Widget build(BuildContext context) {
    if (tour.imageUrl.trim().isEmpty) return _fallback();
    return CachedNetworkImage(
      imageUrl: tour.imageUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) => _fallback(),
      errorWidget: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD9B48C), Color(0xFFA97A50), Color(0xFF6A4528)],
        ),
      ),
      child: Align(
        alignment: const Alignment(0.75, -0.6),
        child: Icon(
          tour.isCommunityRide
              ? Icons.directions_car_filled_rounded
              : Icons.landscape_rounded,
          size: 110,
          color: const Color(0x40FFFFFF),
        ),
      ),
    );
  }
}
