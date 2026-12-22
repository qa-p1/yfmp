import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design/icons.dart';
import '../../core/design/theme.dart';
import '../../core/design/tokens.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/artwork.dart';
import '../../core/widgets/basics.dart';
import '../../engine/audio/queue.dart';
import '../../engine/models.dart';
import 'nav.dart';
import 'sheets.dart';
import 'toast.dart';

class MenuAction {
  const MenuAction(this.label, this.icon, this.run, {this.danger = false});
  final String label;
  final IconData icon;
  final FutureOr<void> Function() run;
  final bool danger;
}

/// Same menu everywhere: a sheet on touch/compact, a popover on desktop
/// (spec 03 §3 "Context menu").
Future<void> showActionMenu(BuildContext context, {required List<MenuAction> actions, Widget? header, Offset? at}) async {
  final c = context.colors;
  final wide = MediaQuery.sizeOf(context).width >= Layout.compactMax;
  if (at != null && wide) {
    // [at] is in window coordinates, so measure against the root overlay and
    // open on the root navigator. The nearest overlay is the content pane's,
    // which starts at the sidebar edge and pushed the menu sideways.
    final overlay = Overlay.of(context, rootOverlay: true).context.findRenderObject()! as RenderBox;
    final chosen = await showMenu<int>(
      context: context,
      useRootNavigator: true,
      color: c.surface2,
      position: RelativeRect.fromRect(overlay.globalToLocal(at) & const Size(1, 1), Offset.zero & overlay.size),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.control),
        side: BorderSide(color: c.line),
      ),
      items: [
        for (final (i, a) in actions.indexed)
          PopupMenuItem<int>(
            value: i,
            height: 40,
            child: Row(
              children: [
                Icon(a.icon, size: 18, color: a.danger ? c.danger : c.text1),
                const SizedBox(width: Space.m),
                Text(a.label, style: TypeScale.callout.copyWith(color: a.danger ? c.danger : c.text1)),
              ],
            ),
          ),
      ],
    );
    if (chosen != null) await actions[chosen].run();
    return;
  }
  final chosen = await showYSheet<int>(
    context,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: Space.m),
      children: [
        if (header != null) Padding(padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.l), child: header),
        SettingsGroup(
          children: [
            for (final (i, a) in actions.indexed) SheetRow(icon: a.icon, label: a.label, danger: a.danger, onTap: () => Navigator.pop(ctx, i)),
          ],
        ),
      ],
    ),
  );
  if (chosen != null) await actions[chosen].run();
}

Widget _menuHeader(BuildContext context, String? art, String title, String? subtitle, {bool circle = false}) {
  final c = context.colors;
  return Row(
    children: [
      ArtworkImage(url: art, size: 56, circle: circle, radius: Radii.art),
      const SizedBox(width: Space.l),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TypeScale.headline.copyWith(color: c.text1, fontWeight: FontWeight.w700),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: Space.xxs),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TypeScale.subhead.copyWith(color: c.text2),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

String shareUrl(String id) {
  if (id.startsWith('ytpl:')) return 'https://music.youtube.com/playlist?list=${id.substring(5)}';
  final raw = id.startsWith('yt:') ? id.substring(3) : id;
  if (raw.startsWith('UC')) return 'https://music.youtube.com/channel/$raw';
  if (raw.startsWith('MPRE')) return 'https://music.youtube.com/browse/$raw';
  return 'https://music.youtube.com/watch?v=$raw';
}

Future<void> copyShareLink(String id) async {
  await Clipboard.setData(ClipboardData(text: shareUrl(id)));
  showToast('Link copied');
}

Future<void> showTrackMenu(BuildContext context, WidgetRef ref, Track t, {Offset? at, VoidCallback? onRemoveFromPlaylist, List<Track>? selection}) async {
  final s = ref.read(servicesProvider);
  final liked = await s.library.isLiked(t.id);
  final dl = ref.read(downloadMapProvider).value?[t.id];
  if (!context.mounted) return;
  await showActionMenu(
    context,
    at: at,
    header: _menuHeader(context, t.artworkUrl, t.title, t.artistLine),
    actions: [
      MenuAction('Play next', YIcons.queue, () {
        s.player.playNext([t]);
        showToast('Playing next');
      }),
      MenuAction('Add to queue', YIcons.queue, () {
        s.player.addToQueue([t]);
        showToast('Added to queue');
      }),
      MenuAction(liked ? 'Unlike' : 'Like', liked ? YIcons.liked : YIcons.like, () => s.library.setLiked(t, !liked)),
      MenuAction('Add to playlist…', YIcons.addToPlaylist, () => showAddToPlaylist(context, ref, [t])),
      if (!t.isLocal)
        dl == null
            ? MenuAction('Download', YIcons.download, () async {
                await s.downloads.enqueue([t]);
                showToast('Downloading');
              })
            : MenuAction('Remove download', YIcons.delete, () => s.downloads.remove(t.id)),
      if (t.albumId != null && !t.albumId!.startsWith('local')) MenuAction('Go to album', YIcons.notes, () => context.openAlbum(t.albumId!)),
      if (t.artists.any((a) => a.id != null)) MenuAction('Go to artist', YIcons.artist, () => goToArtist(context, t)),
      if (!t.isLocal) MenuAction('Start radio', YIcons.radio, () => s.player.startRadio(t)),
      if (!t.isLocal) MenuAction('Share link', YIcons.share, () => copyShareLink(t.id)),
      MenuAction('Track info', YIcons.info, () => showTrackInfo(context, t)),
      if (!t.isLocal)
        MenuAction('Not interested', YIcons.notInterested, () async {
          await s.taste.notInterested(t);
          ref.invalidate(mixesProvider);
          showToast("You'll see less of this");
        }),
      if (onRemoveFromPlaylist != null) MenuAction('Remove from this playlist', YIcons.delete, onRemoveFromPlaylist, danger: true),
      if (t.isLocal) MenuAction('Remove from library', YIcons.delete, () => s.local.removeTrack(t), danger: true),
    ],
  );
}

Future<void> goToArtist(BuildContext context, Track t) async {
  final withIds = t.artists.where((a) => a.id != null).toList();
  if (withIds.length == 1) return context.openArtist(withIds.first.id!);
  await showActionMenu(context, actions: [for (final a in withIds) MenuAction(a.name, YIcons.artist, () => context.openArtist(a.id!))]);
}

Future<void> showTrackInfo(BuildContext context, Track t) => showYSheet<void>(
  context,
  builder: (ctx) {
    final c = ctx.colors;
    final rows = <(String, String?)>[
      ('Artists', t.artistLine),
      ('Album', t.albumTitle),
      ('Year', t.year?.toString()),
      ('Length', t.durationMs == null ? null : formatClock(Duration(milliseconds: t.durationMs!))),
      ('Source', t.isLocal ? 'Your file' : 'YouTube Music'),
      ('File', t.localPath),
      ('ID', t.id),
    ].where((r) => r.$2 != null && r.$2!.isNotEmpty);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: Space.m),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.l),
          child: _menuHeader(ctx, t.artworkUrl, t.title, t.artistLine),
        ),
        SettingsGroup(
          children: [
            for (final (k, v) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 88,
                      child: Text(k, style: TypeScale.callout.copyWith(color: c.text2)),
                    ),
                    Expanded(
                      child: SelectableText(v!, style: TypeScale.callout.copyWith(color: c.text1)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  },
);

Future<void> showAlbumMenu(BuildContext context, WidgetRef ref, AlbumRef a, {Offset? at}) async {
  final s = ref.read(servicesProvider);
  final saved = ref.read(savedAlbumIdsProvider).value?.contains(a.id) ?? false;
  Future<List<Track>> tracks() async => (await ref.read(albumProvider(a.id).future)).tracks;
  final ctx = QueueContext(type: 'album', id: a.id, title: a.title);
  await showActionMenu(
    context,
    at: at,
    header: _menuHeader(context, a.artworkUrl, a.title, a.artistLine),
    actions: [
      MenuAction('Play', YIcons.play, () async => s.player.playContext(ctx, await tracks())),
      MenuAction('Shuffle', YIcons.shuffle, () async => s.player.playContext(ctx, await tracks(), shuffle: true)),
      MenuAction('Play next', YIcons.queue, () async => s.player.playNext(await tracks())),
      MenuAction('Add to queue', YIcons.queue, () async => s.player.addToQueue(await tracks())),
      MenuAction(saved ? 'Remove from library' : 'Save to library', saved ? YIcons.checkCircle : YIcons.addToPlaylist, () => s.library.setAlbumSaved(a, !saved)),
      MenuAction('Download', YIcons.download, () async {
        await s.downloads.enqueue(await tracks());
        showToast('Downloading ${a.title}');
      }),
      MenuAction('Add to playlist…', YIcons.addToPlaylist, () async {
        final list = await tracks();
        if (context.mounted) await showAddToPlaylist(context, ref, list);
      }),
      MenuAction('Share link', YIcons.share, () => copyShareLink(a.id)),
    ],
  );
}

Future<void> showArtistMenu(BuildContext context, WidgetRef ref, ArtistSummary a, {Offset? at}) async {
  final s = ref.read(servicesProvider);
  final following = ref.read(followedIdsProvider).value?.contains(a.id) ?? false;
  await showActionMenu(
    context,
    at: at,
    header: _menuHeader(context, a.thumbnailUrl, a.name, a.subtitle, circle: true),
    actions: [
      MenuAction(following ? 'Unfollow' : 'Follow', YIcons.artist, () => s.library.setArtistFollowed(a, !following)),
      MenuAction('Start radio', YIcons.radio, () async {
        final page = await ref.read(artistProvider(a.id).future);
        if (page.topSongs.isNotEmpty) await s.player.startRadio(page.topSongs.first);
      }),
      MenuAction('Share link', YIcons.share, () => copyShareLink(a.id)),
      MenuAction('Not interested', YIcons.notInterested, () async {
        await s.taste.notInterestedInArtist(a.name);
        ref.invalidate(mixesProvider);
        showToast("You'll see less of ${a.name}");
      }),
    ],
  );
}

Future<void> showItemMenu(BuildContext context, WidgetRef ref, MediaItem item, {Offset? at}) => switch (item) {
  TrackItem(:final track) => showTrackMenu(context, ref, track, at: at),
  AlbumItem(:final album) => showAlbumMenu(context, ref, album, at: at),
  ArtistItem(:final artist) => showArtistMenu(context, ref, artist, at: at),
  PlaylistItem(:final playlist) => showActionMenu(
    context,
    at: at,
    header: _menuHeader(context, playlist.artworkUrl, playlist.title, playlist.subtitle),
    actions: [
      MenuAction('Open', YIcons.notes, () => context.openRemotePlaylist(playlist.id)),
      MenuAction('Import as playlist', YIcons.addToPlaylist, () async {
        final s = ref.read(servicesProvider);
        final remote = await ref.read(remotePlaylistProvider(playlist.id).future);
        await s.playlists.importRemote(remote);
        showToast('Imported ${playlist.title}');
      }),
      MenuAction('Share link', YIcons.share, () => copyShareLink(playlist.id)),
    ],
  ),
};

/// Picker of your playlists plus "New playlist".
Future<void> showAddToPlaylist(BuildContext context, WidgetRef ref, List<Track> tracks) async {
  if (tracks.isEmpty) return;
  final s = ref.read(servicesProvider);
  final lists = await s.playlists.watchAll().first;
  if (!context.mounted) return;
  await showActionMenu(
    context,
    header: Text(
      'Add to playlist',
      style: TypeScale.title2.copyWith(color: context.colors.text1, fontWeight: FontWeight.w800),
    ),
    actions: [
      MenuAction('New playlist', YIcons.add, () async {
        final name = await promptText(context, title: 'New playlist', hint: 'Name', confirm: 'Create');
        if (name == null || name.trim().isEmpty) return;
        final id = await s.playlists.create(name.trim());
        await s.playlists.addTracks(id, tracks);
        showToast('Added to ${name.trim()}');
      }),
      for (final p in lists)
        MenuAction(p.row.name, YIcons.notes, () async {
          final n = await s.playlists.addTracks(p.row.id, tracks);
          showToast(n == 0 ? 'Already in ${p.row.name}' : 'Added to ${p.row.name}');
        }),
    ],
  );
}

Future<String?> promptText(BuildContext context, {required String title, String? hint, String? initial, String confirm = 'Save', int maxLength = 100}) {
  final ctrl = TextEditingController(text: initial);
  return showYDialog<String>(
    context,
    builder: (ctx) => YDialog(
      title: title,
      content: TextField(
        controller: ctrl,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        YButton(label: 'Cancel', kind: YButtonKind.secondary, onPressed: () => Navigator.pop(ctx)),
        ListenableBuilder(
          listenable: ctrl,
          builder: (_, _) => YButton(label: confirm, onPressed: ctrl.text.trim().isEmpty ? null : () => Navigator.pop(ctx, ctrl.text)),
        ),
      ],
    ),
  );
}

Future<bool> confirm(BuildContext context, {required String title, required String message, String action = 'Delete', bool danger = true, String? typeToConfirm}) async {
  final ctrl = TextEditingController();
  final ok = await showYDialog<bool>(
    context,
    builder: (ctx) => YDialog(
      title: title,
      message: message,
      content: typeToConfirm == null
          ? null
          : TextField(
              controller: ctrl,
              decoration: InputDecoration(hintText: 'Type $typeToConfirm'),
            ),
      actions: [
        YButton(label: 'Cancel', kind: YButtonKind.secondary, onPressed: () => Navigator.pop(ctx, false)),
        ListenableBuilder(
          listenable: ctrl,
          builder: (_, _) => YButton(
            label: action,
            kind: danger ? YButtonKind.destructive : YButtonKind.primary,
            onPressed: typeToConfirm != null && ctrl.text != typeToConfirm ? null : () => Navigator.pop(ctx, true),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}
