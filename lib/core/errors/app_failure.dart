/// Every failure the app can show (spec 05 §4.5). Engine code returns or
/// throws these; widgets map [code] to catalogue text via `failureMessage`.
sealed class AppFailure implements Exception {
  const AppFailure([this.detail]);

  /// Developer detail for logs. Never shown to users.
  final String? detail;

  String get code;

  @override
  String toString() => 'AppFailure($code${detail == null ? '' : ': $detail'})';
}

final class OfflineFailure extends AppFailure {
  const OfflineFailure([super.detail]);
  @override
  String get code => 'offline';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([super.detail]);
  @override
  String get code => 'network';
}

final class YoutubeChangedFailure extends AppFailure {
  const YoutubeChangedFailure([super.detail]);
  @override
  String get code => 'youtubeChanged';
}

final class UnplayableFailure extends AppFailure {
  const UnplayableFailure([super.detail]);
  @override
  String get code => 'unplayable';
}

/// Several tracks in a row failed to open (stream refused, no audio
/// output): playback stops instead of racing through the queue.
final class PlaybackStoppedFailure extends AppFailure {
  const PlaybackStoppedFailure([super.detail]);
  @override
  String get code => 'playbackStopped';
}

/// The device gives no sound output: a call or another app holds it, or there
/// is none. No song is to blame, so none is skipped.
final class NoSoundFailure extends AppFailure {
  const NoSoundFailure([super.detail]);
  @override
  String get code => 'noSound';
}

final class RegionBlockedFailure extends AppFailure {
  const RegionBlockedFailure([super.detail]);
  @override
  String get code => 'regionBlocked';
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.detail]);
  @override
  String get code => 'notFound';
}

/// YouTube Music answered, but with nothing in the page: an album, playlist
/// or artist that is blocked in this country or was taken down.
final class NotAvailableFailure extends AppFailure {
  const NotAvailableFailure([super.detail]);
  @override
  String get code => 'notAvailable';
}

final class StorageFullFailure extends AppFailure {
  const StorageFullFailure([super.detail]);
  @override
  String get code => 'storageFull';
}

final class DownloadFailure extends AppFailure {
  const DownloadFailure([super.detail]);
  @override
  String get code => 'downloadFailed';
}

final class SyncPausedFailure extends AppFailure {
  const SyncPausedFailure([super.detail]);
  @override
  String get code => 'syncPaused';
}

final class SyncAuthFailure extends AppFailure {
  const SyncAuthFailure([super.detail]);
  @override
  String get code => 'syncAuth';
}

final class SyncSchemaOldFailure extends AppFailure {
  const SyncSchemaOldFailure([super.detail]);
  @override
  String get code => 'syncSchemaOld';
}

final class SyncLimitFailure extends AppFailure {
  const SyncLimitFailure([super.detail]);
  @override
  String get code => 'syncLimit';
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure([super.detail]);
  @override
  String get code => 'permission';
}

final class LocalFileMissingFailure extends AppFailure {
  const LocalFileMissingFailure([super.detail]);
  @override
  String get code => 'localFileMissing';
}

final class OnOtherDeviceFailure extends AppFailure {
  const OnOtherDeviceFailure(this.deviceName, [super.detail]);
  final String deviceName;
  @override
  String get code => 'onOtherDevice';
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([super.detail]);
  @override
  String get code => 'unknown';
}

/// Wraps any thrown object into an [AppFailure].
AppFailure asFailure(Object error) => switch (error) {
  final AppFailure f => f,
  _ => UnknownFailure(error.toString()),
};
