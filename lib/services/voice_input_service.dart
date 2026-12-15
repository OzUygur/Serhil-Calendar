import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// One-tap voice capture for quick-add. Picks the recogniser locale matching
/// the app language when the device offers it.
class VoiceInputService {
  final SpeechToText _speech = SpeechToText();
  bool _available = false;

  bool get isListening => _speech.isListening;

  static const _preferredLocales = {
    'ug': ['ug_CN', 'ug-CN', 'ug'],
    'tr': ['tr_TR', 'tr-TR', 'tr'],
    'en': ['en_US', 'en-US', 'en_GB', 'en'],
  };

  Future<bool> init() async {
    if (_available) return true;
    try {
      _available = await _speech.initialize();
    } catch (_) {
      _available = false;
    }
    return _available;
  }

  Future<String?> _localeFor(String languageCode) async {
    final locales = await _speech.locales();
    final ids = locales.map((l) => l.localeId).toSet();
    for (final candidate in _preferredLocales[languageCode] ?? const <String>[]) {
      if (ids.contains(candidate)) return candidate;
    }
    // Uyghur recognisers are rare; fall back to the device default.
    return null;
  }

  Future<bool> listen({
    required String languageCode,
    required void Function(String text, bool isFinal) onResult,
  }) async {
    if (!await init()) return false;
    final localeId = await _localeFor(languageCode);
    await _speech.listen(
      onResult: (SpeechRecognitionResult r) => onResult(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
      ),
    );
    return true;
  }

  Future<void> stop() => _speech.stop();
}
