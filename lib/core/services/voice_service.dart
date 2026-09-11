import 'dart:async';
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
  bool _isSpeaking = false;
  Completer<void>? _speechCompleter;

  /// Returns true if assistant is currently speaking or playing audio.
  bool get isSpeaking => _isSpeaking;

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

    void onSpeechFinished() {
      _isSpeaking = false;
      if (_speechCompleter != null && !_speechCompleter!.isCompleted) {
        _speechCompleter!.complete();
      }
    }

    _flutterTts.setCompletionHandler(() => onSpeechFinished());
    _flutterTts.setCancelHandler(() => onSpeechFinished());
    _flutterTts.setErrorHandler((_) => onSpeechFinished());

    _audioPlayer.onPlayerComplete.listen((_) => onSpeechFinished());

    await initStt();
  }

  /// Initializes or re-initializes Speech-To-Text (e.g., if permissions granted dynamically).
  Future<bool> initStt() async {
    try {
      _isSttInitialized = await _speechToText.initialize(
        onError: (val) => debugPrint('STT Error: $val'),
        onStatus: (val) => debugPrint('STT Status: $val'),
      );
      return _isSttInitialized;
    } catch (e) {
      debugPrint('VoiceService initStt exception: $e');
      _isSttInitialized = false;
      return false;
    }
  }

  bool get isSttInitialized => _isSttInitialized;
  Future<bool> get hasSttPermission => _speechToText.hasPermission;
  bool get isSttAvailable => _speechToText.isAvailable;

  /// Plays studio-grade pre-recorded Indian neural audio for the given key and language.
  /// Falls back to offline Flutter TTS if key is not found or dynamic text is provided.
  Future<void> speakKey(String audioKey, {String lang = 'hi', String? fallbackText, bool wait = false}) async {
    final isCelebrationAudio = audioKey.endsWith('_win') || audioKey.contains('praise');
    if (!isGameAudioEnabled && !audioKey.startsWith('open_') && !isCelebrationAudio) {
      return;
    }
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

    await _audioPlayer.stop();
    try {
      await _flutterTts.stop();
    } catch (_) {}

    _speechCompleter = Completer<void>();
    _isSpeaking = true;

    final assetPath = 'audio/voice/$cleanLang/$audioKey.mp3';
    try {
      // Verify asset exists in bundle
      await rootBundle.load('assets/$assetPath');
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
      if (wait) {
        await _speechCompleter?.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      }
      return;
    } catch (e) {
      debugPrint("VoiceService: Asset $assetPath not available: $e");
      // Try English fallback audio if target language not found
      if (cleanLang != 'en') {
        try {
          final enPath = 'audio/voice/en/$audioKey.mp3';
          await rootBundle.load('assets/$enPath');
          await _audioPlayer.stop();
          await _audioPlayer.play(AssetSource(enPath));
          if (wait) {
            await _speechCompleter?.future.timeout(const Duration(seconds: 20), onTimeout: () {});
          }
          return;
        } catch (_) {}
      }
    }

    // Dynamic text fallback with offline TTS
    if (fallbackText != null && fallbackText.isNotEmpty) {
      await speak(fallbackText, lang: cleanLang, wait: wait);
    } else {
      _isSpeaking = false;
      if (_speechCompleter != null && !_speechCompleter!.isCompleted) {
        _speechCompleter!.complete();
      }
    }
  }

  Future<void> speak(String text, {String? lang, bool wait = false}) async {
    await _audioPlayer.stop();
    try {
      await _flutterTts.stop();
    } catch (_) {}

    _speechCompleter = Completer<void>();
    _isSpeaking = true;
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
      if (wait) {
        await _speechCompleter?.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      }
    } catch (e) {
      debugPrint("VoiceService: TTS speak error: $e");
      _isSpeaking = false;
      if (_speechCompleter != null && !_speechCompleter!.isCompleted) {
        _speechCompleter!.complete();
      }
    }
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    if (_speechCompleter != null && !_speechCompleter!.isCompleted) {
      _speechCompleter!.complete();
    }
    await _audioPlayer.stop();
    await _flutterTts.stop();
  }

  Future<bool> startListening(
    Function(String) onResult, {
    Function(String)? onPartialResult,
    String? lang,
  }) async {
    // 1. Microphone must NEVER listen while assistant is actively speaking its reply!
    if (_isSpeaking) {
      debugPrint('VoiceService: Microphone blocked - Assistant is currently speaking its reply.');
      return false;
    }

    // 2. Dynamic check: re-initialize if STT was not available or permission was granted after app start
    if (!_isSttInitialized || !_speechToText.isAvailable) {
      final ok = await initStt();
      if (!ok) {
        debugPrint('VoiceService: STT initialization failed or permission denied.');
        return false;
      }
    }

    // 2. Stop audio/speech playback
    await _audioPlayer.stop();
    await _flutterTts.stop();

    // 3. Resolve target locale if supported
    String? localeId;
    if (lang != null && lang.isNotEmpty) {
      final clean = lang.toLowerCase().trim();
      if (clean.contains('hi') || clean.contains('hindi')) {
        localeId = 'hi_IN';
      } else if (clean.contains('en')) {
        localeId = 'en_IN';
      } else if (clean.contains('bn') || clean.contains('bengali')) {
        localeId = 'bn_IN';
      }
    }

    String lastWords = '';
    Timer? silenceDebounceTimer;

    void submitIfValid() {
      silenceDebounceTimer?.cancel();
      silenceDebounceTimer = null;
      final recognized = lastWords.trim();
      if (recognized.isNotEmpty) {
        lastWords = '';
        _speechToText.stop();
        onResult(recognized);
      }
    }

    try {
      await _speechToText.listen(
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            lastWords = words;
            if (onPartialResult != null) {
              onPartialResult(words);
            }
          }
          if (result.finalResult) {
            submitIfValid();
          } else if (words.isNotEmpty) {
            // Auto-submit recognized words after 1.8s pause for OEM engines that don't emit finalResult
            silenceDebounceTimer?.cancel();
            silenceDebounceTimer = Timer(const Duration(milliseconds: 1800), () {
              submitIfValid();
            });
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 3),
          cancelOnError: true,
          partialResults: true,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('VoiceService listen error: $e');
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _speechToText.stop();
    } catch (_) {}
  }
}
