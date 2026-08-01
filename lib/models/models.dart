/// BOOKIE domain models.
///
/// These shapes double as the API contract. Every model has fromJson so the
/// mock repository and the future FastAPI backend return identical objects —
/// switching from mock to live is a one-line change in the provider, not a
/// rewrite of any screen.

/// Where a fare number came from. This distinction is the honest core of the
/// product: ONDC returns a real quote, everything else is our own estimate.
enum FareSource {
  /// Real quote from an open-network provider. Bookable in-app.
  confirmed,

  /// Our prediction. The provider's own app confirms the final fare.
  estimate,
}

/// What a provider adapter can actually do. Drives which button appears.
enum ProviderTier {
  /// Development stub.
  simulated,

  /// Pre-fill and hand off to the provider's app.
  deeplink,

  /// Fare estimate only, no booking.
  quoteOnly,

  /// Full search → book → track in-platform (ONDC/Beckn).
  fullBooking,
}

enum TransportMode { auto, bike, cab, cabXl, metro, bus, rail, walk }

extension TransportModeX on TransportMode {
  String get tag => switch (this) {
        TransportMode.auto => 'AUTO',
        TransportMode.bike => 'BIKE',
        TransportMode.cab => 'CAB',
        TransportMode.cabXl => 'XL',
        TransportMode.metro => 'METRO',
        TransportMode.bus => 'BUS',
        TransportMode.rail => 'RAIL',
        TransportMode.walk => 'WALK',
      };

  static TransportMode parse(String s) => switch (s.toLowerCase()) {
        'auto' => TransportMode.auto,
        'bike' => TransportMode.bike,
        'cab' => TransportMode.cab,
        'cab_xl' || 'xl' => TransportMode.cabXl,
        'metro' => TransportMode.metro,
        'bus' => TransportMode.bus,
        'rail' => TransportMode.rail,
        _ => TransportMode.walk,
      };
}

class Place {
  const Place({
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.isSaved = false,
  });

  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final bool isSaved;

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        name: j['name'] as String,
        address: j['address'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        isSaved: j['is_saved'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'lat': lat,
        'lng': lng,
        'is_saved': isSaved,
      };
}

/// One provider's price for a given vehicle type.
class ProviderQuote {
  const ProviderQuote({
    required this.name,
    required this.fare,
    required this.source,
    required this.tier,
  });

  final String name;
  final int fare;
  final FareSource source;
  final ProviderTier tier;

  bool get isConfirmed => source == FareSource.confirmed;

  /// "₹210" when confirmed, "≈₹235" when estimated. The approximation sign
  /// is doing real work — it must never appear on a confirmed quote.
  String get displayFare => '${isConfirmed ? '' : '≈'}₹$fare';

  String get sourceLabel => isConfirmed ? 'confirmed price' : 'estimate';

  /// Confirmed quotes book in-platform; everything else opens the provider.
  String get actionLabel => isConfirmed ? 'Book' : 'Open app';

  factory ProviderQuote.fromJson(Map<String, dynamic> j) => ProviderQuote(
        name: j['name'] as String,
        fare: (j['fare'] as num).round(),
        source: (j['confirmed'] as bool? ?? false)
            ? FareSource.confirmed
            : FareSource.estimate,
        tier: switch (j['tier'] as String? ?? 'deeplink') {
          'full_booking' => ProviderTier.fullBooking,
          'quote_only' => ProviderTier.quoteOnly,
          'simulated' => ProviderTier.simulated,
          _ => ProviderTier.deeplink,
        },
      );
}

/// A vehicle type with every provider offering it, cheapest first.
class RideOption {
  RideOption({
    required this.mode,
    required this.label,
    required this.etaMinutes,
    required this.waitMinutes,
    required this.seats,
    required this.co2Kg,
    required this.vehicleDetail,
    required this.note,
    required List<ProviderQuote> providers,
  }) : providers = [...providers]..sort((a, b) => a.fare.compareTo(b.fare));

  final TransportMode mode;
  final String label;
  final int etaMinutes;
  final int waitMinutes;
  final int seats;
  final double co2Kg;
  final String vehicleDetail;
  final String note;
  final List<ProviderQuote> providers;

  ProviderQuote get cheapest => providers.first;

  /// "2 MIN WAIT · 3 SEATS · 1.4 KG CO₂"
  /// Kept short deliberately — this sits on one line inside a card and must
  /// survive the largest permitted text scale without wrapping.
  String get meta =>
      '$waitMinutes MIN · $seats ${seats == 1 ? "HELMET" : "SEATS"} · ${co2Kg.toStringAsFixed(1)}KG CO₂';

  String get summaryFare =>
      'from ${cheapest.displayFare} · ${providers.length} providers · $etaMinutes min';

  factory RideOption.fromJson(Map<String, dynamic> j) => RideOption(
        mode: TransportModeX.parse(j['mode'] as String),
        label: j['label'] as String,
        etaMinutes: (j['eta_minutes'] as num).round(),
        waitMinutes: (j['wait_minutes'] as num).round(),
        seats: (j['seats'] as num).round(),
        co2Kg: (j['co2_kg'] as num).toDouble(),
        vehicleDetail: j['vehicle_detail'] as String? ?? '',
        note: j['note'] as String? ?? '',
        providers: (j['providers'] as List)
            .map((p) => ProviderQuote.fromJson(p as Map<String, dynamic>))
            .toList(),
      );
}

/// One segment of a composed journey.
class JourneyLeg {
  const JourneyLeg({
    required this.mode,
    required this.from,
    required this.to,
    required this.fare,
    required this.durationMinutes,
    required this.provider,
    required this.detail,
  });

  final TransportMode mode;
  final String from;
  final String to;
  final int fare;
  final int durationMinutes;
  final String provider;
  final String detail;

  String get route => '$from → $to';

  factory JourneyLeg.fromJson(Map<String, dynamic> j) => JourneyLeg(
        mode: TransportModeX.parse(j['mode'] as String),
        from: j['from'] as String,
        to: j['to'] as String,
        fare: (j['fare'] as num).round(),
        durationMinutes: (j['duration_minutes'] as num).round(),
        provider: j['provider'] as String? ?? '',
        detail: j['detail'] as String? ?? '',
      );
}

/// A composed multi-modal journey — the thing that makes BOOKIE different
/// from a ride-hailing app. Always carries an explanation.
class Journey {
  const Journey({
    required this.id,
    required this.legs,
    required this.totalFare,
    required this.totalMinutes,
    required this.arrivalTime,
    required this.explanation,
    required this.badge,
    this.co2SavedKg = 0,
  });

  final String id;
  final List<JourneyLeg> legs;
  final int totalFare;
  final int totalMinutes;
  final String arrivalTime;

  /// Plain-language reason this journey was chosen. Never optional —
  /// an unexplained recommendation is the thing we are competing against.
  final String explanation;

  final String badge;
  final double co2SavedKg;

  factory Journey.fromJson(Map<String, dynamic> j) => Journey(
        id: j['id'] as String,
        legs: (j['legs'] as List)
            .map((l) => JourneyLeg.fromJson(l as Map<String, dynamic>))
            .toList(),
        totalFare: (j['total_fare'] as num).round(),
        totalMinutes: (j['total_minutes'] as num).round(),
        arrivalTime: j['arrival_time'] as String,
        explanation: j['explanation'] as String,
        badge: j['badge'] as String? ?? 'RECOMMENDED',
        co2SavedKg: (j['co2_saved_kg'] as num?)?.toDouble() ?? 0,
      );
}

/// The parsed user request. Only [destination] is truly required; the rest
/// are filled by slot-filling with sensible defaults.
class TripRequest {
  const TripRequest({
    required this.destination,
    this.origin,
    this.arriveBy,
    this.budget,
    this.partySize = 1,
    this.priority = 'balanced',
  });

  final String destination;
  final String? origin;
  final String? arriveBy;
  final int? budget;
  final int partySize;
  final String priority;

  Map<String, dynamic> toJson() => {
        'destination': destination,
        'origin': origin,
        'arrive_by': arriveBy,
        'budget': budget,
        'party_size': partySize,
        'priority': priority,
      };

  /// "Ambattur → T. Nagar · before 9:00 AM · under ₹150"
  String get summary {
    final parts = <String>[
      if (origin != null) '$origin → $destination' else destination,
      if (arriveBy != null) 'before $arriveBy',
      if (budget != null) 'under ₹$budget',
      if (partySize > 1) '$partySize people',
    ];
    return parts.join(' · ');
  }
}

/// Everything the options screen needs, in one response.
class SearchResult {
  const SearchResult({
    required this.request,
    required this.rides,
    required this.recommended,
  });

  final TripRequest request;
  final List<RideOption> rides;

  /// Null when no multi-modal journey beats the direct rides.
  final Journey? recommended;

  factory SearchResult.fromJson(Map<String, dynamic> j) => SearchResult(
        request: TripRequest(
          destination: j['request']['destination'] as String,
          origin: j['request']['origin'] as String?,
          arriveBy: j['request']['arrive_by'] as String?,
          budget: (j['request']['budget'] as num?)?.round(),
          partySize: (j['request']['party_size'] as num?)?.round() ?? 1,
        ),
        rides: (j['rides'] as List)
            .map((r) => RideOption.fromJson(r as Map<String, dynamic>))
            .toList(),
        recommended: j['recommended'] == null
            ? null
            : Journey.fromJson(j['recommended'] as Map<String, dynamic>),
      );
}
