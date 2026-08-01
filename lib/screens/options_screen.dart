import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/widgets.dart';

/// The core screen.
///
/// Direct rides sit at the top because a user who wants a cab now must not
/// scroll past anything. The composed journey sits below them, clearly
/// marked — a suggestion, never an interception.
class OptionsScreen extends ConsumerStatefulWidget {
  const OptionsScreen({super.key, required this.result});
  final SearchResult result;

  @override
  ConsumerState<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends ConsumerState<OptionsScreen> {
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final r = widget.result;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Constraint bar — the request stays visible so every price is
            // read against the budget the user actually set.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  horizontal: BkSpace.lg, vertical: BkSpace.md),
              color: c.primarySoft,
              child: Row(
                children: [
                  BkPressable(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.arrow_back,
                        size: 20, color: c.primaryDeep),
                  ),
                  const SizedBox(width: BkSpace.md),
                  Expanded(
                    child: Text(
                      r.request.summary,
                      style: BkType.small(c.primaryDeep),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(BkSpace.lg),
                children: [
                  Text('Choose a ride', style: BkType.heading(c.ink)),
                  const SizedBox(height: BkSpace.md),

                  for (var i = 0; i < r.rides.length; i++) ...[
                    _RideCard(
                      ride: r.rides[i],
                      budget: r.request.budget,
                      expanded: _open == i,
                      onToggle: () =>
                          setState(() => _open = _open == i ? -1 : i),
                    ),
                    const SizedBox(height: BkSpace.md),
                  ],

                  if (r.recommended != null) ...[
                    const SizedBox(height: BkSpace.sm),
                    _JourneyCard(journey: r.recommended!),
                  ],

                  const SizedBox(height: BkSpace.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RideCard extends StatelessWidget {
  const _RideCard({
    required this.ride,
    required this.budget,
    required this.expanded,
    required this.onToggle,
  });

  final RideOption ride;
  final int? budget;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final over = budget != null && ride.cheapest.fare > budget!;

    return BkCard(
      padding: EdgeInsets.zero,
      selected: expanded,
      child: Column(
        children: [
          BkPressable(
            onTap: onToggle,
            scale: 0.995,
            child: Padding(
              padding: const EdgeInsets.all(BkSpace.lg),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(BkRadius.chip),
                    ),
                    child: Center(
                      child: Text(ride.mode.tag,
                          style: BkType.meta(c.primary)),
                    ),
                  ),
                  const SizedBox(width: BkSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ride.label, style: BkType.bodyStrong(c.ink)),
                        const SizedBox(height: 3),
                        Text(
                          ride.summaryFare,
                          style: BkType.small(over ? c.warn : c.ink2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ride.meta,
                          style: BkType.meta(c.ink3),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: BkMotion.base,
                    curve: BkMotion.curve,
                    child: Icon(Icons.keyboard_arrow_down,
                        color: c.ink3, size: 22),
                  ),
                ],
              ),
            ),
          ),

          // Provider rows. This is the comparison the whole screen exists for.
          AnimatedSize(
            duration: BkMotion.base,
            curve: BkMotion.curve,
            child: expanded
                ? Column(
                    children: [
                      Divider(height: 1, color: c.line),
                      for (final p in ride.providers)
                        _ProviderRow(quote: p, budget: budget),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(BkSpace.lg, 0,
                            BkSpace.lg, BkSpace.lg),
                        child: Text(
                          'Estimates come from our own model. The provider '
                          'confirms the final fare in their app.',
                          style: BkType.small(c.ink3),
                        ),
                      ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({required this.quote, required this.budget});
  final ProviderQuote quote;
  final int? budget;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final over = budget != null && quote.fare > budget!;

    final labelColor = quote.isConfirmed
        ? c.primary
        : (over ? c.warn : c.ink3);

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: BkSpace.lg, vertical: BkSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Name + source label. Flexible so long labels ellipsize instead
          // of pushing the fare and button off the edge.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quote.name,
                  style: BkType.body(c.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (quote.isConfirmed) ...[
                      Icon(Icons.check_circle, size: 12, color: c.primary),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        quote.sourceLabel,
                        style: BkType.small(labelColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (over) ...[
                  const SizedBox(height: 2),
                  Text('over budget', style: BkType.meta(c.warn)),
                ],
              ],
            ),
          ),
          const SizedBox(width: BkSpace.sm),
          Text(
            quote.displayFare,
            style: BkType.fare(over ? c.warn : c.ink),
          ),
          const SizedBox(width: BkSpace.sm),
          BkPressable(
            onTap: () {},
            child: Container(
              constraints: const BoxConstraints(minWidth: 78),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                  horizontal: BkSpace.md, vertical: BkSpace.sm),
              decoration: BoxDecoration(
                color: quote.isConfirmed ? c.primary : c.card,
                borderRadius: BorderRadius.circular(BkRadius.chip),
                border: Border.all(
                    color: quote.isConfirmed ? c.primary : c.line),
              ),
              child: Text(
                quote.actionLabel,
                maxLines: 1,
                style: BkType.small(
                  quote.isConfirmed ? Colors.white : c.primaryDeep,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The composed journey. Legs are drawn on a connected track so it reads as
/// one plan rather than two separate bookings.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.journey});
  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Container(
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(BkRadius.card),
        border: Border.all(color: c.primaryLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                BkSpace.lg, BkSpace.lg, BkSpace.lg, BkSpace.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: BkSpace.sm, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(journey.badge,
                      style: BkType.meta(Colors.white)),
                ),
                const Spacer(),
                Text('Bookie journey', style: BkType.meta(c.primaryDeep)),
              ],
            ),
          ),

          for (var i = 0; i < journey.legs.length; i++)
            _LegRow(
              leg: journey.legs[i],
              isLast: i == journey.legs.length - 1,
            ),

          Padding(
            padding: const EdgeInsets.all(BkSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('₹${journey.totalFare}',
                        style: BkType.fareLarge(c.primaryDeep)),
                    const SizedBox(width: BkSpace.md),
                    Expanded(
                      child: Text(
                        'arrives ${journey.arrivalTime} · ${journey.totalMinutes} min',
                        style: BkType.small(c.ink2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BkSpace.md),

                // The explanation. Never optional — an unexplained
                // recommendation is exactly what we are competing against.
                Container(
                  padding: const EdgeInsets.all(BkSpace.md),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(BkRadius.chip),
                  ),
                  child: Text(journey.explanation, style: BkType.small(c.ink2)),
                ),
                const SizedBox(height: BkSpace.lg),

                BkButton(label: 'Book this journey', onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegRow extends StatelessWidget {
  const _LegRow({required this.leg, required this.isLast});
  final JourneyLeg leg;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BkSpace.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.primarySoft, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: c.primaryLine)),
              ],
            ),
            const SizedBox(width: BkSpace.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : BkSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        BkTag(label: leg.mode.tag),
                        const SizedBox(width: BkSpace.sm),
                        Expanded(
                          child: Text(leg.route,
                              style: BkType.bodyStrong(c.ink)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '₹${leg.fare} · ${leg.durationMinutes} min · ${leg.provider}',
                      style: BkType.small(c.ink2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
