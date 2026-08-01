import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';

class _Slide {
  const _Slide(this.title, this.body, this.chips);
  final String title;
  final String body;
  final List<String> chips;
}

const _slides = [
  _Slide(
    'Every option, one search.',
    'Metro, rail, bus, auto, bike and cab — real fares and real timings, side by side. No app switching.',
    ['METRO', 'RAIL', 'BUS', 'AUTO', 'BIKE', 'CAB'],
  ),
  _Slide(
    'A suggestion, not an order.',
    'Set pickup and drop, and Bookie marks the best-value journey and explains why. You are always free to pick another.',
    ['TRAFFIC', 'FARE', 'SAFETY', 'CO₂', 'ETA'],
  ),
  _Slide(
    'Book the whole journey once.',
    'One payment covers every leg. Live guidance keeps you on plan and shares your trip with someone you trust.',
    ['1 PAYMENT', 'LIVE ETA', 'QR PASS', 'SOS'],
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(duration: BkMotion.base, curve: BkMotion.curve);
    } else {
      _finish();
    }
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: BkMotion.base,
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: a,
          child: const HomeScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: BkSpace.lg, top: BkSpace.sm),
                child: BkPressable(
                  onTap: _finish,
                  child: Padding(
                    padding: const EdgeInsets.all(BkSpace.sm),
                    child: Text('Skip', style: BkType.small(c.ink3)),
                  ),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),

            // Progress dots — the active one stretches rather than just
            // changing colour, so position is readable at a glance.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: BkMotion.base,
                  curve: BkMotion.curve,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active ? c.primary : c.line,
                    borderRadius: BorderRadius.circular(BkRadius.pill),
                  ),
                );
              }),
            ),
            const SizedBox(height: BkSpace.xl),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                  BkSpace.xl, 0, BkSpace.xl, BkSpace.xl),
              child: BkButton(
                label: _page == _slides.length - 1 ? 'Get started' : 'Continue',
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BkSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Signature element: a transit-line ribbon. Stops sit on a track,
          // which is the product's whole idea rendered as one graphic.
          _Ribbon(chips: slide.chips),
          const SizedBox(height: BkSpace.xxxl),
          Text(slide.title, style: BkType.display(c.ink)),
          const SizedBox(height: BkSpace.md),
          Text(slide.body, style: BkType.body(c.ink2)),
        ],
      ),
    );
  }
}

/// Horizontal track with mode stops along it.
class _Ribbon extends StatelessWidget {
  const _Ribbon({required this.chips});
  final List<String> chips;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return SizedBox(
      height: 96,
      child: Stack(
        children: [
          Positioned(
            left: 0, right: 0, top: 44,
            child: Container(height: 3, color: c.primaryLine),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  Column(
                    children: [
                      SizedBox(
                        height: 40,
                        child: Center(
                          child: Text(chips[i], style: BkType.meta(c.primary)),
                        ),
                      ),
                      Container(
                        width: 11, height: 11,
                        decoration: BoxDecoration(
                          color: i.isEven ? c.primary : c.bg,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.primary, width: 2.5),
                        ),
                      ),
                    ],
                  ),
                  if (i < chips.length - 1) const SizedBox(width: 18),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
