import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/errors/messages.dart';
import '../../core/widgets/basics.dart';
import '../../engine/models.dart';
import '../common/nav.dart';
import '../common/tiles.dart';
import '../home/home_page.dart';

/// A mood or genre page: YouTube's shelves for it.
class MoodScreen extends ConsumerWidget {
  const MoodScreen({required this.mood, super.key});
  final MoodCategory mood;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(moodPageProvider(mood));
    final tint = MoodTile.tileColor(mood, c.surface3);
    return Scaffold(
      backgroundColor: c.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 160,
            backgroundColor: tint,
            leading: YIconButton(icon: YIcons.back, label: 'Back', color: Colors.white, onPressed: () => context.pop()),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: Space.l),
              title: Text(mood.title, style: TypeScale.title2.copyWith(color: Colors.white)),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [tint, Color.lerp(tint, c.bg, 0.6)!]),
                ),
              ),
            ),
          ),
          ...switch (async) {
            AsyncData(:final value) when value.isEmpty => [
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(icon: YIcons.note, message: 'Nothing here right now.'),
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
              const SliverToBoxAdapter(child: SizedBox(height: Space.x5 * 2)),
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
      ),
    );
  }
}
