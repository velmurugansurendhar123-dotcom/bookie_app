import '../models/models.dart';

/// The seam between UI and data.
///
/// Screens depend on this interface only. Swapping [MockBookieRepository] for
/// an HTTP implementation later changes one line in the provider and nothing
/// else in the app.
abstract class BookieRepository {
  Future<List<Place>> recentPlaces();
  Future<List<Place>> searchPlaces(String query);
  Future<SearchResult> search(TripRequest request);
  Future<BookingResult> book({
    required String optionId,
    required String providerName,
    required bool confirmed,
  });
}

/// Discriminated booking outcome. A plain bool cannot express "we handed off
/// to Rapido and cannot know what happened next", which is the honest state
/// for every closed-platform provider.
sealed class BookingResult {
  const BookingResult();
}

/// Booked in-platform. We have a real order and can track it.
class BookingConfirmed extends BookingResult {
  const BookingConfirmed({required this.reference, this.qrPayload});
  final String reference;

  /// Present for metro/bus tickets issued as a QR pass.
  final String? qrPayload;
}

/// Deep-linked to the provider. We do not and cannot know the outcome —
/// the user confirms it on return.
class BookingHandoff extends BookingResult {
  const BookingHandoff({required this.provider, required this.deepLink});
  final String provider;
  final String deepLink;
}

class BookingFailed extends BookingResult {
  const BookingFailed(this.reason);
  final String reason;
}

/// In-memory implementation with real Chennai geography and defensible fares.
/// Latency is simulated so the loading states get exercised during development
/// rather than only appearing once the real network is attached.
class MockBookieRepository implements BookieRepository {
  static const _recents = [
    Place(name: 'T. Nagar', address: 'Chennai, Tamil Nadu', lat: 13.0418, lng: 80.2341),
    Place(name: 'AG-DMS Metro Station', address: 'Anna Salai, Thousand Lights', lat: 13.0398, lng: 80.2530),
    Place(name: 'Koyambedu Metro Station', address: 'Jawaharlal Nehru Rd, Koyambedu', lat: 13.0694, lng: 80.1948),
  ];

  static const _more = [
    Place(name: 'Home', address: 'Ambattur Estate Rd, Chennai 600058', lat: 13.1143, lng: 80.1548, isSaved: true),
    Place(name: 'Office', address: 'Pondy Bazaar, T. Nagar · Gate 2', lat: 13.0405, lng: 80.2337, isSaved: true),
    Place(name: 'Egmore Railway Station', address: 'Egmore, Chennai', lat: 13.0732, lng: 80.2609),
    Place(name: 'CMBT Bus Terminus', address: 'Koyambedu, Chennai', lat: 13.0694, lng: 80.1948),
    Place(name: 'Guindy', address: 'Chennai, Tamil Nadu', lat: 13.0067, lng: 80.2206),
    Place(name: 'Chennai Airport', address: 'Meenambakkam, Chennai', lat: 12.9941, lng: 80.1709),
  ];

  @override
  Future<List<Place>> recentPlaces() async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _recents;
  }

  @override
  Future<List<Place>> searchPlaces(String query) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final all = [..._recents, ..._more];
    if (query.trim().isEmpty) return all;
    final q = query.toLowerCase();
    return all
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.address.toLowerCase().contains(q))
        .toList();
  }

  @override
  Future<SearchResult> search(TripRequest request) async {
    // Deliberately slow: the agent pipeline is the real bottleneck, so the
    // UI must be built against a realistic wait from day one.
    await Future.delayed(const Duration(milliseconds: 900));

    final rides = [
      RideOption(
        mode: TransportMode.auto,
        label: 'Auto',
        etaMinutes: 22,
        waitMinutes: 2,
        seats: 3,
        co2Kg: 1.4,
        vehicleDetail: 'Auto rickshaw · 3 seats',
        note: 'Metered fare. Payment goes to the driver directly.',
        providers: const [
          ProviderQuote(name: 'Rapido', fare: 198, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'Namma Yatri', fare: 210, source: FareSource.confirmed, tier: ProviderTier.fullBooking),
          ProviderQuote(name: 'Uber', fare: 235, source: FareSource.estimate, tier: ProviderTier.deeplink),
        ],
      ),
      RideOption(
        mode: TransportMode.bike,
        label: 'Bike taxi',
        etaMinutes: 19,
        waitMinutes: 3,
        seats: 1,
        co2Kg: 0.9,
        vehicleDetail: 'Bike taxi · 1 helmet',
        note: 'Light rain expected after 5 PM. You should arrive before it starts.',
        providers: const [
          ProviderQuote(name: 'Rapido', fare: 88, source: FareSource.confirmed, tier: ProviderTier.fullBooking),
          ProviderQuote(name: 'Uber Moto', fare: 95, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'Ola Bike', fare: 104, source: FareSource.estimate, tier: ProviderTier.deeplink),
        ],
      ),
      RideOption(
        mode: TransportMode.cab,
        label: 'Cab AC',
        etaMinutes: 31,
        waitMinutes: 5,
        seats: 4,
        co2Kg: 2.1,
        vehicleDetail: 'Sedan · 4 seats · AC',
        note: 'Anna Salai traffic may add up to 14 minutes at this hour.',
        providers: const [
          ProviderQuote(name: 'Ola', fare: 198, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'Uber Go', fare: 210, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'BluSmart', fare: 246, source: FareSource.estimate, tier: ProviderTier.deeplink),
        ],
      ),
      RideOption(
        mode: TransportMode.cabXl,
        label: 'Cab XL',
        etaMinutes: 32,
        waitMinutes: 7,
        seats: 6,
        co2Kg: 2.6,
        vehicleDetail: 'SUV · 6 seats · AC',
        note: 'Useful when travelling as a group or with luggage.',
        providers: const [
          ProviderQuote(name: 'Uber XL', fare: 352, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'Ola Prime SUV', fare: 378, source: FareSource.estimate, tier: ProviderTier.deeplink),
          ProviderQuote(name: 'BluSmart XL', fare: 410, source: FareSource.estimate, tier: ProviderTier.deeplink),
        ],
      ),
    ];

    const recommended = Journey(
      id: 'jrny_auto_metro',
      legs: [
        JourneyLeg(
          mode: TransportMode.auto,
          from: 'Ambattur',
          to: 'Koyambedu',
          fare: 110,
          durationMinutes: 22,
          provider: 'Namma Yatri',
          detail: 'Confirmed fare',
        ),
        JourneyLeg(
          mode: TransportMode.metro,
          from: 'Koyambedu',
          to: 'AG-DMS',
          fare: 40,
          durationMinutes: 15,
          provider: 'CMRL Metro',
          detail: 'Blue line · QR ticket',
        ),
      ],
      totalFare: 150,
      totalMinutes: 37,
      arrivalTime: '8:47 AM',
      explanation:
          '₹60 cheaper than a direct cab and still arrives before 9 AM. '
          'The metro leg skips Anna Salai, which is congested until about 9:20.',
      badge: 'RECOMMENDED',
      co2SavedKg: 1.8,
    );

    return SearchResult(
      request: request,
      rides: rides,
      recommended: recommended,
    );
  }

  @override
  Future<BookingResult> book({
    required String optionId,
    required String providerName,
    required bool confirmed,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1100));

    if (confirmed) {
      return BookingConfirmed(
        reference: 'BK${DateTime.now().millisecondsSinceEpoch % 100000}',
        qrPayload: optionId.contains('metro') ? 'CMRL-QR-DEMO' : null,
      );
    }
    return BookingHandoff(
      provider: providerName,
      deepLink: 'https://m.uber.com/ul/',
    );
  }
}
