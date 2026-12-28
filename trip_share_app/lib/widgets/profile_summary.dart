import 'package:flutter/material.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/utils/formatters.dart';
import 'package:trip_share_app/widgets/glass.dart';

/// Top of the profile: a bronze member card and the traveller's next trip.
class ProfileSummary extends StatelessWidget {
  const ProfileSummary({
    super.key,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.trips,
    required this.onOpenTrip,
  });

  final String name;
  final String email;
  final String photoUrl;
  final List<JoinedTour> trips;
  final ValueChanged<Tour> onOpenTrip;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // isChatAvailable is false once a booking is completed or cancelled.
    final upcoming =
        trips
            .where(
              (trip) =>
                  trip.isChatAvailable && !trip.tour.startDate.isBefore(today),
            )
            .toList()
          ..sort((a, b) => a.tour.startDate.compareTo(b.tour.startDate));

    return Column(
      children: [
        _buildMemberCard(upcoming.length),
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildNextTrip(upcoming.first),
        ],
      ],
    );
  }

  Widget _buildMemberCard(int upcomingCount) {
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 25,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: DesignColors.primaryGradient,
        borderRadius: BorderRadius.circular(Corners.lg),
      ),
      child: Stack(
        children: [
          for (final (right, size) in const [(-50.0, 190.0), (60.0, 130.0)])
            Positioned(
              right: right,
              bottom: -50,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1FFFFFFF),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              height: 1.15,
                              letterSpacing: -0.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 60,
                      height: 60,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        color: Color(0x40FFFFFF),
                        shape: BoxShape.circle,
                      ),
                      child: photoUrl.isEmpty
                          ? initial
                          : Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => initial,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                GlassPill(
                  onPhoto: true,
                  icon: Icons.luggage_rounded,
                  label: upcomingCount == 0
                      ? 'No upcoming trips'
                      : '$upcomingCount upcoming '
                            '${upcomingCount == 1 ? 'trip' : 'trips'}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextTrip(JoinedTour trip) {
    final tour = trip.tour;
    return GlassCard(
      onTap: () => onOpenTrip(tour),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your next trip',
                  style: TextStyle(
                    color: DesignColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tour.name,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatShortDate(tour.startDate)}, '
                  '${formatClock(tour.startDate)} · '
                  '${trip.persons} ${trip.persons == 1 ? 'person' : 'people'}',
                  style: const TextStyle(
                    color: DesignColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const GlassIconTile(Icons.arrow_outward_rounded),
        ],
      ),
    );
  }
}
