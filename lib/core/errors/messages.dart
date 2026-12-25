import 'app_failure.dart';

/// User-facing messages for every failure code (spec 03 §13 catalogue).
const failureMessages = {
  'offline': "You're offline. Downloaded music still plays.",
  'network': "Couldn't reach YouTube Music. Check your connection and try again.",
  'youtubeChanged': 'YouTube Music changed something on its side. Try again later or update yfmp.',
  'unplayable': "This song can't be played right now. Skipping to the next one.",
  'playbackStopped': "Couldn't play the last few songs, so playback paused. Check your connection, then press play to try again.",
  'noSound': "The sound of this device is taken or missing right now. The music goes on by itself when it's back.",
  'regionBlocked': "This song isn't available in your region.",
  'notFound': "This page doesn't exist anymore.",
  'notAvailable': "YouTube Music sent an empty page. Try again. If it stays empty, it's blocked in your country or was taken down.",
  'storageFull': 'Your device is out of space. Free some space or remove downloads.',
  'downloadFailed': 'Download failed. Retry, or check your connection.',
  'syncPaused': "Sync is paused because your Supabase project is asleep. Open Supabase to restore it; it's free.",
  'syncAuth': 'Sign in again to keep syncing.',
  'syncSchemaOld': 'Your sync database needs a quick update.',
  'syncLimit': 'Your Supabase project hit a free-plan limit. Sync will resume when it resets.',
  'permission': 'yfmp needs permission to do that. Open settings to allow it.',
  'localFileMissing': 'This file was moved or deleted.',
  'onOtherDevice': 'This song is a file on another device. It can only play there.',
  'unknown': 'Something went wrong. Try again. If it keeps happening, export logs from About.',
};

String failureMessageFor(String codeOrMessage) => failureMessages[codeOrMessage] ?? codeOrMessage;

/// Never shows raw exception text: unknown errors get the generic line.
String userMessage(Object error) {
  final f = asFailure(error);
  return failureMessages[f.code] ?? failureMessages['unknown']!;
}
