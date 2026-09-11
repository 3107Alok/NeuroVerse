import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

class VoiceService {
  final FlutterTts _flutterTts = FlutterTts();
  final SpeechToText _speechToText = SpeechToText();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isSttInitialized = false;
  /// Specifically controls in-game sound effects & game instructions.
  /// Conversational Voice Assistant (microphone & AI voice replies) remains active!
  bool isGameAudioEnabled = true;

  void setGameAudioEnabled(bool enabled) {
    isGameAudioEnabled = enabled;
    if (!enabled) {
      _audioPlayer.stop();
    }
  }

  void setAudioEnabled(bool enabled) => setGameAudioEnabled(enabled);
  bool get isAudioEnabled => isGameAudioEnabled;

  Future<void> playAudioTestCue({String lang = 'en'}) async {
    try {
      await _audioPlayer.stop();
      final cleanLang = (lang.toLowerCase().contains('hi') || lang.toLowerCase().contains('hindi')) ? 'hi' : 'en';
      final assetPath = 'audio/voice/$cleanLang/match_find.mp3';
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (_) {
      try {
        await _flutterTts.speak("Sound effects active");
      } catch (_) {}
    }
  }

  Future<void> stopGameAudio() async {
    await _audioPlayer.stop();
  }

  Future<void> init() async {
    // Configure natural Indian speech rate & pitch
    await _flutterTts.setLanguage("hi-IN");
    await _flutterTts.setSpeechRate(0.42); // Slower, gentle rate for elderly
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    _isSttInitialized = await _speechToText.initialize(
      onError: (val) => debugPrint('STT Error: $val'),
      onStatus: (val) => debugPrint('STT Status: $val'),
    );
  }

  /// Plays studio-grade pre-recorded Indian neural audio for the given key and language.
  /// Falls back to offline Flutter TTS if key is not found or dynamic text is provided.
  Future<void> speakKey(String audioKey, {String lang = 'hi', String? fallbackText}) async {
    // Normalize language code
    String cleanLang = lang.toLowerCase().trim();
    if (cleanLang.contains('hindi') || cleanLang == 'hi') {
      cleanLang = 'hi';
    } else if (cleanLang.contains('bengali') || cleanLang.contains('বাংলা') || cleanLang == 'bn') {
      cleanLang = 'bn';
    } else if (cleanLang.contains('assam') || cleanLang.contains('অসমীয়া') || cleanLang == 'as') {
      cleanLang = 'as';
    } else if (cleanLang.contains('manipuri') || cleanLang.contains('মণিপুরী') || cleanLang == 'mni') {
      cleanLang = 'mni';
    } else if (cleanLang.contains('mizo') || cleanLang == 'lus' || cleanLang == 'miz') {
      cleanLang = 'miz';
    } else {
      cleanLang = 'en';
    }

    final assetPath = 'audio/voice/$cleanLang/$audioKey.mp3';
    try {
      // Verify asset exists in bundle
      await rootBundle.load('assets/$assetPath');
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
      return;
    } catch (_) {
      // Try English fallback audio if target language not found
      if (cleanLang != 'en') {
        try {
          final enPath = 'audio/voice/en/$audioKey.mp3';
          await rootBundle.load('assets/$enPath');
          await _audioPlayer.stop();
          await _audioPlayer.play(AssetSource(enPath));
          return;
        } catch (_) {}
      }
    }

    // Dynamic text fallback with offline TTS
    if (fallbackText != null && fallbackText.isNotEmpty) {
      await speak(fallbackText);
    }
  }

  Future<void> speak(String text, {String? lang}) async {
    await _audioPlayer.stop();
    try {
      await _flutterTts.stop();
    } catch (_) {}
    if (lang != null && lang.isNotEmpty) {
      String clean = lang.toLowerCase().trim();
      String ttsLang = 'hi-IN';
      if (clean.startsWith('en')) {
        ttsLang = 'en-IN';
      } else if (clean.startsWith('bn')) {
        ttsLang = 'bn-IN';
      } else if (clean.startsWith('as')) {
        ttsLang = 'as-IN';
      } else if (clean.startsWith('mni')) {
        ttsLang = 'mni-IN';
      } else if (clean.startsWith('lus') || clean.startsWith('miz')) {
        ttsLang = 'lus-IN';
      }
      try {
        final isAvail = await _flutterTts.isLanguageAvailable(ttsLang);
        if (isAvail == 1) {
          await _flutterTts.setLanguage(ttsLang);
        } else {
          await _flutterTts.setLanguage(clean.startsWith('en') ? 'en-IN' : 'hi-IN');
        }
      } catch (_) {
        try {
          await _flutterTts.setLanguage('hi-IN');
        } catch (_) {}
      }
    }
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("VoiceService: TTS speak error: $e");
    }
  }

  Future<void> stopSpeaking() async {
    await _audioPlayer.stop();
    await _flutterTts.stop();
  }

  Future<void> startListening(Function(String) onResult) async {
    if (!_isSttInitialized) return;
    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        }
      },
    );
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
  }
}
