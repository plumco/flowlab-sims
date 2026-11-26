import 'flow_testing_audio_stub.dart'
    if (dart.library.html) 'flow_testing_audio_web.dart';

/// Service providing Web Audio acoustic sound synthesis for Flow Testing Lab
class FlowTestingAudioService {
  /// Plays an 8-second live synthesized acoustic preview of water flow sound based on soundDbA
  static bool playAcousticPreview(
    double soundDbA, {
    double volume = 0.8,
    bool isMuted = false,
    bool isHighChalk = false,
  }) {
    return AcousticAudioPlatform.playAcousticPreview(soundDbA, volume, isMuted, isHighChalk);
  }

  /// Sets audio preview master volume (0.0 to 1.0)
  static void setVolume(double volume) {
    AcousticAudioPlatform.setVolume(volume);
  }

  /// Mutes or unmutes the audio preview
  static void setMute(bool isMuted) {
    AcousticAudioPlatform.setMute(isMuted);
  }

  /// Stops any currently playing acoustic audio preview
  static void stop() {
    AcousticAudioPlatform.stopAcousticPreview();
  }

  /// Whether an acoustic audio preview is currently playing
  static bool get isPlaying => AcousticAudioPlatform.isPlaying;

  /// Returns the descriptive acoustic label based on the live soundDbA formula value:
  /// - <= 15: "Silent Flow - Low Noise"
  /// - 16-25: "Standard Water Flow"
  /// - > 25: "Loud - Only Weight Increased, Not Acoustic"
  static String getAcousticLabel(double soundDbA, {bool isHighChalk = false}) {
    if (isHighChalk || soundDbA > 25.0) {
      return 'Loud - Only Weight Increased, Not Acoustic';
    } else if (soundDbA <= 15.0) {
      return 'Silent Flow - Low Noise';
    } else {
      return 'Standard Flow - Light Vibration';
    }
  }
}
