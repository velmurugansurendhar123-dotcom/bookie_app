import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../main.dart';
import '../models/models.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/widgets.dart';
import 'thinking_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  List<Place> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load('');
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load(String q) async {
    setState(() => _loading = true);
    final r = await ref.read(repositoryProvider).searchPlaces(q);
    if (mounted) setState(() { _results = r; _loading = false; });
  }

  void _pick(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ThinkingScreen(destination: place)),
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
            Padding(
              padding: const EdgeInsets.all(BkSpace.lg),
              child: Row(
                children: [
                  BkPressable(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.only(right: BkSpace.md),
                      child: Icon(Icons.arrow_back, color: c.ink, size: 22),
                    ),
                  ),
                  Expanded(child: Text('Where to?', style: BkType.heading(c.ink))),
                ],
              ),
            ),

            // From / To pair, connected by a line so the journey reads as
            // one thing rather than two unrelated fields.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: BkSpace.lg),
              child: Container(
                padding: const EdgeInsets.all(BkSpace.lg),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(BkRadius.card),
                  border: Border.all(color: c.line),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 9, height: 9,
                          decoration: BoxDecoration(
                            color: c.primary, shape: BoxShape.circle,
                          ),
                        ),
                        Container(width: 1.5, height: 26, color: c.line),
                        Container(
                          width: 9, height: 9,
                          decoration: BoxDecoration(
                            color: c.warn,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: BkSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ambattur OT', style: BkType.body(c.ink2)),
                          const SizedBox(height: BkSpace.lg),
                          TextField(
                            controller: _field,
                            focusNode: _focus,
                            onChanged: _load,
                            style: BkType.bodyStrong(c.ink),
                            cursorColor: c.primary,
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Search destination',
                              hintStyle: BkType.body(c.ink3),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: BkSpace.lg),

            Expanded(
              child: _loading
                  ? const _SkeletonList()
                  : _results.isEmpty
                      ? _Empty(query: _field.text)
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: BkSpace.lg),
                          itemCount: _results.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1, color: c.line),
                          itemBuilder: (_, i) => _PlaceRow(
                            place: _results[i],
                            onTap: () => _pick(_results[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onTap});
  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return BkPressable(
      onTap: onTap,
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: BkSpace.lg),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(BkRadius.chip),
              ),
              child: Icon(
                place.isSaved ? Icons.star_rounded : Icons.history,
                size: 18,
                color: place.isSaved ? c.warn : c.ink3,
              ),
            ),
            const SizedBox(width: BkSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: BkType.bodyStrong(c.ink)),
                  const SizedBox(height: 2),
                  Text(
                    place.address,
                    style: BkType.small(c.ink3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer-free skeleton: shaped blocks that match the real rows, so the
/// screen reads as filling in rather than blocked.
class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: BkSpace.lg),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: BkSpace.lg),
        child: Row(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(BkRadius.chip),
              ),
            ),
            const SizedBox(width: BkSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 12, width: 140, color: c.surface),
                  const SizedBox(height: 7),
                  Container(height: 10, width: 200, color: c.surface),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final c = context.bk;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BkSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off_outlined, size: 32, color: c.ink3),
            const SizedBox(height: BkSpace.lg),
            Text('No places match "$query"',
                style: BkType.bodyStrong(c.ink), textAlign: TextAlign.center),
            const SizedBox(height: BkSpace.sm),
            Text('Try a landmark, metro station or area name.',
                style: BkType.small(c.ink3), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
