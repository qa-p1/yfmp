import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/basics.dart';
import '../../engine/models.dart';
import '../common/art_glow.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../home/home_page.dart';
import 'detail_common.dart';

/// A mood or genre page: YouTube's shelves for it.
class MoodScreen extends ConsumerWidget {
  const MoodScreen({required this.mood, super.key});
  final MoodCategory mood;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(moodPageProvider(mood));
    final tint = MoodTile.tileColor(mood, c.accent);
    return DetailScaffold(
      title: mood.title,
      header: MoodHeader(title: mood.title, color: tint),
      slivers: [
        ...switch (async) {
          AsyncData(:final value) when value.isEmpty => [
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(icon: YIcons.note, title: 'Nothing here yet', message: 'Check back later for new picks.'),
            ),
          ],
          AsyncData(:final value) => [
            for (final shelf in value.where((s) => s.items.isNotEmpty)) ...[
              SliverToBoxAdapter(
                child: Gutter(child: SectionHeader(title: shelf.title)),
              ),
              SliverToBoxAdapter(
                child: MediaShelf(items: shelf.items, onOpen: context.openItem),
              ),
            ],
          ],
          AsyncError(:final error) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorState(message: userMessage(error), onRetry: () => ref.invalidate(moodPageProvider(mood))),
            ),
          ],
          _ => [
            const SliverToBoxAdapter(
              child: Gutter(
                child: Padding(
                  padding: EdgeInsets.only(top: Space.xl),
                  child: SkeletonRows(count: 6),
                ),
              ),
            ),
          ],
        },
      ],
    );
  }
}

/// Top of a mood page: the mood's own colour glowing behind its name.
class MoodHeader extends StatelessWidget {
  const MoodHeader({required this.title, required this.color, super.key});
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final w = MediaQuery.sizeOf(context).width;
    final g = Layout.gutter(w);
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: ArtGlow(height: 360, colors: [color, Color.lerp(color, const Color(0xFF000000), 0.4)!]),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(g, 96, g, Space.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mood and genre',
                  style: TypeScale.footnote.copyWith(color: c.text2, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: Space.xs),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TypeScale.largeTitle.copyWith(color: c.text1, fontSize: w < 360 ? 38 : 46, fontWeight: FontWeight.w800, height: 1.02, letterSpacing: -1.2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
