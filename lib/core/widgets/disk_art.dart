import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/artwork/artwork_store.dart';

/// A cover read through the [ArtworkStore]: from disk when it's there, so
/// art shows offline; from the network (and then saved) when it isn't.
@immutable
class DiskArtImage extends ImageProvider<DiskArtImage> {
  const DiskArtImage(this.url, this.store);
  final String url;
  final ArtworkStore store;

  @override
  Future<DiskArtImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(DiskArtImage key, ImageDecoderCallback decode) => MultiFrameImageStreamCompleter(codec: _codec(decode), scale: 1, debugLabel: url);

  Future<ui.Codec> _codec(ImageDecoderCallback decode) async {
    final bytes = await store.load(url);
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) => other is DiskArtImage && other.url == url;

  @override
  int get hashCode => url.hashCode;
}

/// The provider for a remote cover: disk-backed once the store is set up.
ImageProvider remoteArt(String url) {
  final store = ArtworkStore.shared;
  return store == null ? NetworkImage(url) : DiskArtImage(url, store);
}
