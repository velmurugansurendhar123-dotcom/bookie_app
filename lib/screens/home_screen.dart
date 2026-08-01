import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../main.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/widgets.dart';
import 'search_screen.dart';

const _pickup = LatLng(13.1143, 80.1548); // Ambattur

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    final dark = ref.watch(darkModeProvider);

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          // Map owns the screen. Everything else floats over it.
          Positioned.fill(
            child: ColorFiltered(
              // Invert tiles for dark mode rather than shipping a second
              // tile source. Cheap, and keeps the map legible.
              colorFilter: dark
                  ? const ColorFilter.matrix([
                      -1, 0, 0, 0, 255,
                      0, -1, 0, 0, 255,
                      0, 0, -1, 0, 255,
                      0, 0, 0, 1, 0,
                    ])
                  : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
              child: FlutterMap(
                options: const MapOptions(
                  initialCenter: _pickup,
                  initialZoom: 15,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.bookie.bookie_app',
                  ),
                ],
              ),
            ),
          ),

          // Pickup pin, centred and static — the map moves under it.
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 180),
              child: _PickupPin(color: c.primary),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(BkSpace.lg),
                  child: Row(
                    children: [
                      const _Logo(),
                      const Spacer(),
                      BkPressable(
                        onTap: () => ref
                            .read(darkModeProvider.notifier)
                            .update((d) => !d),
                        child: BkGlass(
                          radius: BkRadius.pill,
                          padding: const EdgeInsets.all(BkSpace.md),
                          child: Icon(
                            dark ? Icons.light_mode : Icons.dark_mode,
                            size: 18,
                            color: c.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const _BottomPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return BkGlass(
      radius: BkRadius.pill,
      padding: const EdgeInsets.symmetric(
          horizontal: BkSpace.lg, vertical: BkSpace.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18, height: 18,
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Container(
                width: 6, height: 6,
                decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: BkSpace.sm),
          Text('BOOKIE', style: BkType.bodyStrong(c.ink)),
        ],
      ),
    );
  }
}

class _PickupPin extends StatelessWidget {
  const _PickupPin({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(BkRadius.chip),
          ),
          child: Text('PICKUP', style: BkType.meta(Colors.white)),
        ),
        const SizedBox(height: 4),
        Container(width: 2, height: 14, color: color),
        Container(
          width: 14, height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ],
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel();

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
          BkSpace.xl, BkSpace.xl, BkSpace.xl, BkSpace.xxl),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(BkRadius.sheet),
        ),
        boxShadow: BkShadow.sheet(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38, height: 4,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(BkRadius.pill),
              ),
            ),
          ),
          const SizedBox(height: BkSpace.xl),

          Text('Ambattur OT', style: BkType.small(c.ink3)),
          const SizedBox(height: BkSpace.xs),

          BkPressable(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(BkSpace.lg),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(BkRadius.card),
                border: Border.all(color: c.line),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 20, color: c.ink3),
                  const SizedBox(width: BkSpace.md),
                  Expanded(
                    child: Text(
                      'Where do you want to go?',
                      style: BkType.body(c.ink3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BkSpace.lg),

          Row(
            children: [
              const _Quick(icon: Icons.home_outlined, label: 'Home'),
              const SizedBox(width: BkSpace.md),
              const _Quick(icon: Icons.work_outline, label: 'Office'),
              const SizedBox(width: BkSpace.md),
              const _Quick(icon: Icons.star_outline, label: 'Saved'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Expanded(
      child: BkPressable(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: BkSpace.md),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(BkRadius.chip),
            border: Border.all(color: c.line),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: c.primary),
              const SizedBox(height: 5),
              Text(label, style: BkType.small(c.ink2)),
            ],
          ),
        ),
      ),
    );
  }
}
