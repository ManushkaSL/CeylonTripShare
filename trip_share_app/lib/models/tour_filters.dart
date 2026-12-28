import 'package:trip_share_app/models/tour.dart';

/// The home feed's filter choices and the rules that apply them.
class TourFilters {
  const TourFilters({
    this.category = 'All',
    this.location = '',
    this.duration = '',
    this.priceBucket = 'Any',
    this.availability = 'Any',
    this.minRating = 0,
  });

  final String category;
  final String location;
  final String duration;
  final String priceBucket; // Any, Budget, Under50, 50-200, Premium
  final String availability; // Any, Available, Limited, FullyBooked
  final double minRating;

  /// Filters set in the sheet. Category is excluded: its chip is always visible.
  int get activeCount => [
    location.isNotEmpty,
    duration.isNotEmpty,
    priceBucket != 'Any',
    availability != 'Any',
    minRating > 0,
  ].where((active) => active).length;

  TourFilters copyWith({
    String? category,
    String? location,
    String? duration,
    String? priceBucket,
    String? availability,
    double? minRating,
  }) {
    return TourFilters(
      category: category ?? this.category,
      location: location ?? this.location,
      duration: duration ?? this.duration,
      priceBucket: priceBucket ?? this.priceBucket,
      availability: availability ?? this.availability,
      minRating: minRating ?? this.minRating,
    );
  }

  List<Tour> apply(List<Tour> tours, {String query = '', DateTime? date}) {
    final q = query.trim().toLowerCase();
    return tours.where((tour) {
      if (category != 'All' &&
          tour.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (location.isNotEmpty &&
          !tour.startLocation.toLowerCase().contains(location.toLowerCase())) {
        return false;
      }
      if (duration.isNotEmpty &&
          !tour.tourFeatures.any(
            (feature) => feature.toLowerCase().contains(duration.toLowerCase()),
          )) {
        return false;
      }
      if (!_matchesPrice(tour.price) || !_matchesSeats(tour.remainingSeats)) {
        return false;
      }
      if (minRating > 0 && tour.rating < minRating) return false;
      if (date != null &&
          (tour.startDate.year != date.year ||
              tour.startDate.month != date.month ||
              tour.startDate.day != date.day)) {
        return false;
      }
      return q.isEmpty ||
          tour.name.toLowerCase().contains(q) ||
          tour.startLocation.toLowerCase().contains(q) ||
          tour.category.toLowerCase().contains(q);
    }).toList();
  }

  bool _matchesPrice(double price) => switch (priceBucket) {
    'Budget' => price < 20,
    'Under50' => price > 0 && price < 50,
    '50-200' => price >= 50 && price <= 200,
    'Premium' => price > 200,
    _ => true,
  };

  bool _matchesSeats(int seats) => switch (availability) {
    'Available' => seats > 2,
    'Limited' => seats > 0 && seats <= 2,
    'FullyBooked' => seats == 0,
    _ => true,
  };
}
