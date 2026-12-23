import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yfmp/core/design/colors.dart';
import 'package:yfmp/core/design/theme.dart';
import 'package:yfmp/core/widgets/artwork.dart';
import 'package:yfmp/core/widgets/disk_art.dart';
import 'package:yfmp/engine/artwork/artwork_store.dart';

void main() {
  tearDown(() => ArtworkStore.shared = null);

  testWidgets('remote covers go through the disk store once it is set up', (t) async {
    final tmp = Directory.systemTemp.createTempSync('art');
    addTearDown(() => tmp.deleteSync(recursive: true));
    ArtworkStore.shared = ArtworkStore(cacheDir: tmp, keepDir: tmp, fetch: (_) async => Uint8List(0));
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(YColors.dark(AccentChoice.values.first)),
        home: const Scaffold(body: ArtworkImage(url: 'https://lh3.googleusercontent.com/a=w60-h60', size: 48)),
      ),
    );
    final image = t.widget<Image>(find.byType(Image));
    final provider = image.image is ResizeImage ? (image.image as ResizeImage).imageProvider : image.image;
    expect(provider, isA<DiskArtImage>());
  });
}
