import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

/// Web implementation using the live synthesized pink-noise audio graph in web/index.html.
class AcousticAudioPlatform {
  static JSObject? _getSynth() {
    try {
      final prop = _window.getProperty('__HuliotAcousticSynth'.toJS);
      if (prop != null && !prop.isUndefined && !prop.isNull) {
        return prop as JSObject;
      }
    } catch (_) {}
    return null;
  }

  static bool playAcousticPreview(double soundDbA, double volume, bool isMuted, bool isHighChalk) {
    try {
      final synth = _getSynth();
      if (synth != null) {
        final res = synth.callMethod(
          'playAcousticPreview'.toJS,
          soundDbA.toJS,
          volume.toJS,
          isMuted.toJS,
          isHighChalk.toJS,
        );
        if (res != null && !res.isUndefined && !res.isNull) {
          return (res as JSBoolean).toDart;
        }
      }
    } catch (_) {}
    return false;
  }

  static void stopAcousticPreview() {
    try {
      final synth = _getSynth();
      synth?.callMethod('stopAcousticPreview'.toJS);
    } catch (_) {}
  }

  static void setVolume(double vol) {
    try {
      final synth = _getSynth();
      synth?.callMethod('setVolume'.toJS, vol.toJS);
    } catch (_) {}
  }

  static void setMute(bool muted) {
    try {
      final synth = _getSynth();
      synth?.callMethod('setMute'.toJS, muted.toJS);
    } catch (_) {}
  }

  static bool get isPlaying {
    try {
      final synth = _getSynth();
      if (synth != null) {
        final res = synth.callMethod('getIsPlaying'.toJS);
        if (res != null && !res.isUndefined && !res.isNull) {
          return (res as JSBoolean).toDart;
        }
      }
    } catch (_) {}
    return false;
  }
}
