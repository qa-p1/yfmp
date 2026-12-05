package io.github.qap1.yfmp

import com.ryanheise.audioservice.AudioServiceActivity

// audio_service needs its activity subclass so the media session and the
// Flutter engine are shared with the background playback service.
class MainActivity : AudioServiceActivity()
