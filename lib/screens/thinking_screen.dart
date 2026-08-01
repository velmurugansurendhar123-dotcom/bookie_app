import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import '../models/models.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import 'options_screen.dart';

/// What the agents are doing, in the user's language.
/// This screen is where the reasoning becomes visible — users forgive a
/// two-second wait when they can see work happening, and this is the only
/// moment the multi-agent architecture is legible to them.
const _steps = [
  ('Checking live traffic', '2 corridors'),
  ('Checking metro & bus timings', 'on time'),
  ('Comparing fares', '7 providers'),
  ('Finding the safest route', 'well-lit'),
  ('Optimising arrival', 'before 9:00 AM'),
];

class ThinkingScreen extends ConsumerStatefulWidget {
  const ThinkingScreen({super.key, required this.destination});
  final Place destination;

  @override
  ConsumerState<ThinkingScreen> createState() => _ThinkingScreenState();
}

class _ThinkingScreenState extends ConsumerState<ThinkingScreen> {
  int _step = 0;
  Timer? _timer;
  SearchResult? _result;

  @override
  void initState() {
    super.initState();
    _tick();
    _fetch();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    _timer = Timer.periodic(const Duration(milliseconds: 340), (t) {
      if (!mounted) return;
      setState(() => _step++);
      if (_step >= _steps.length) {
        t.cancel();
        _maybeAdvance();
      }
    });
  }

  Future<void> _fetch() async {
    final r = await ref.read(repositoryProvider).search(
          TripRequest(
            destination: widget.destination.name,
            origin: 'Ambattur OT',
            arriveBy: '9:00 AM',
            budget: 150,
          ),
        );
    if (!mounted) return;
    _result = r;
    _maybeAdvance();
  }

  /// Advance only when both the animation and the data are ready, so the
  /// transition never feels truncated or artificially padded.
  void _maybeAdvance() {
    if (!mounted || _result == null || _step < _steps.length) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: BkMotion.base,
        pageBuilder: (_, a, __) =>
            FadeTransition(opacity: a, child: OptionsScreen(result: _result!)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BkSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: BkSpace.xxl),
              Text('Planning your journey',
                  style: BkType.title(c.ink)),
              const SizedBox(height: BkSpace.sm),
              Text(
                'Ambattur OT → ${widget.destination.name}',
                style: BkType.body(c.ink2),
              ),
              const SizedBox(height: BkSpace.xxxl),

              for (var i = 0; i < _steps.length; i++)
                _StepRow(
                  label: _steps[i].$1,
                  result: _steps[i].$2,
                  done: i < _step,
                  active: i == _step,
                ),

              const Spacer(),
              Text(
                'Comparing metro, bus, auto, bike and cab across every provider.',
                style: BkType.small(c.ink3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.result,
    required this.done,
    required this.active,
  });

  final String label;
  final String result;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return AnimatedOpacity(
      opacity: done ? 1 : (active ? 0.6 : 0.28),
      duration: BkMotion.base,
      child: Padding(
        padding: const EdgeInsets.only(bottom: BkSpace.xl),
        child: Row(
          children: [
            AnimatedContainer(
              duration: BkMotion.base,
              curve: BkMotion.curve,
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: done ? c.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? c.primary : c.line,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: BkSpace.md),
            Expanded(child: Text(label, style: BkType.body(c.ink))),
            AnimatedOpacity(
              opacity: done ? 1 : 0,
              duration: BkMotion.fast,
              child: Text(result, style: BkType.meta(c.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
