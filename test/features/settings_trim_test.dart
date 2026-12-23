import 'package:flutter_test/flutter_test.dart';
import 'package:yfmp/features/settings/settings_screen.dart';

void main() {
  test('settings come down to the sections that matter', () {
    expect(SettingsSection.values.map((s) => s.name), ['playback', 'downloads', 'storage', 'appearance', 'home', 'sync', 'library', 'desktop', 'privacy']);
  });

  test('old section links still land somewhere sensible', () {
    expect(settingsSectionFor('quality'), SettingsSection.playback);
    expect(settingsSectionFor('auto'), SettingsSection.playback);
    expect(settingsSectionFor('downloads'), SettingsSection.downloads);
    expect(settingsSectionFor('nope'), isNull);
    expect(settingsSectionFor(null), isNull);
  });

  group('one automatic downloads choice covers likes and most played', () {
    test('reads the two stored settings as one value', () {
      expect(autoDownloadValue(liked: false, top: 0), 'off');
      expect(autoDownloadValue(liked: true, top: 0), 'liked');
      expect(autoDownloadValue(liked: true, top: 50), 'liked_50');
      expect(autoDownloadValue(liked: false, top: 25), 'top_25');
    });

    test('writes one value back as the two settings', () {
      expect(autoDownloadSettings('off'), (liked: false, top: 0));
      expect(autoDownloadSettings('liked'), (liked: true, top: 0));
      expect(autoDownloadSettings('liked_100'), (liked: true, top: 100));
      expect(autoDownloadSettings('top_25'), (liked: false, top: 25));
    });

    test('every value round-trips, and an older mix still shows as picked', () {
      for (final liked in [true, false]) {
        for (final top in [0, 25, 50, 100]) {
          final v = autoDownloadValue(liked: liked, top: top);
          expect(autoDownloadSettings(v), (liked: liked, top: top));
          expect(autoDownloadOptions(v).keys, contains(v));
        }
      }
    });
  });
}
