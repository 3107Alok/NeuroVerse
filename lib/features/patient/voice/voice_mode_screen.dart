import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../core/localization/app_translations.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../games/common/game_intro_screen.dart';
import '../games/memory_match/memory_match_screen.dart';
import '../games/focus_finder/focus_finder_screen.dart';
import '../games/pattern_path/pattern_path_screen.dart';

class VoiceModeScreen extends StatefulWidget {
  const VoiceModeScreen({super.key});

  @override
  State<VoiceModeScreen> createState() => _VoiceModeScreenState();
}

class _VoiceModeScreenState extends State<VoiceModeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _spokenText = '';
  bool _isListening = false;
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_spokenText.isEmpty) {
      _spokenText = context.tr('speak_now');
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startListening();
    });
  }

  void _startListening() {
    if (_isListening) return;
    final voiceService = context.read<VoiceService>();
    setState(() {
      _isListening = true;
      _spokenText = '...';
    });
    _controller.repeat(reverse: true);
    
    voiceService.startListening((text) async {
      if (!mounted) return;
      setState(() {
        _spokenText = '"$text"';
      });
      
      // Stop listening while we process and respond
      await voiceService.stopListening();
      
      // Simulate AI processing delay
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      
      final appProvider = context.read<AppProvider>();
      final defaultVoiceLang = appProvider.voiceLanguage ?? appProvider.userLanguage ?? 'hi';
      final lowerText = text.toLowerCase();

      // Smart Multi-lingual Auto-Detection
      String targetLang = defaultVoiceLang;
      if (lowerText.contains('নমস্কার') || lowerText.contains('কেমন') || lowerText.contains('ভয়') || 
          lowerText.contains('অস্বস্তি') || lowerText.contains('খেলা') || lowerText.contains('kemon') || lowerText.contains('bhalo')) {
        targetLang = 'bn';
      } else if (lowerText.contains('নমস্কাৰ') || lowerText.contains('কেনে') || lowerText.contains('অস্থিৰ') || 
                 lowerText.contains('খেল') || lowerText.contains('আছোঁ') || lowerText.contains('nomoskar')) {
        targetLang = 'as';
      } else if (lowerText.contains('খুরুমজরি') || lowerText.contains('করম্না') || lowerText.contains('শান্নবা') || 
                 lowerText.contains('khurumjari') || lowerText.contains('touri')) {
        targetLang = 'mni';
      } else if (lowerText.contains('chibai') || lowerText.contains('lungngai') || lowerText.contains('tan') || 
                 lowerText.contains('engtin') || lowerText.contains('vawiin')) {
        targetLang = 'miz';
      } else if (lowerText.contains('नमस्ते') || lowerText.contains('डर') || lowerText.contains('घबराहट') || 
                 lowerText.contains('khelna') || lowerText.contains('khel') || lowerText.contains('mujhe') || 
                 lowerText.contains('karo') || lowerText.contains('hai') || lowerText.contains('kaise') || 
                 lowerText.contains('darr') || lowerText.contains('udas') || lowerText.contains('shuru')) {
        targetLang = 'hi';
      } else if (lowerText.contains('hello') || lowerText.contains('hi') || lowerText.contains('anxious') || 
                 lowerText.contains('nervous') || lowerText.contains('start') || lowerText.contains('focus') || 
                 lowerText.contains('pattern') || lowerText.contains('memory')) {
        if (defaultVoiceLang.toLowerCase().contains('en') || lowerText.contains('hello') || lowerText.contains('start')) {
          targetLang = 'en';
        }
      }

      String response = "I'm listening and here to support you.";
      String? audioKey;
      
      // Normalized language check helper
      final tl = targetLang.toLowerCase();
      final isHi = tl.contains('hi') || tl.contains('hindi');
      final isBn = tl.contains('bn') || tl.contains('bengali') || tl.contains('বাংলা');
      final isAs = tl.contains('as') || tl.contains('assam') || tl.contains('অসমীয়া');
      final isMni = tl.contains('mni') || tl.contains('manipuri') || tl.contains('মৈতৈলোন');
      final isMiz = tl.contains('miz') || tl.contains('lus') || tl.contains('mizo');

      if (lowerText.contains('hello') || lowerText.contains('hi') || lowerText.contains('namaste') || 
          lowerText.contains('নমস্কার') || lowerText.contains('নমস্কাৰ') || lowerText.contains('খুরুমজরি') || lowerText.contains('chibai')) {
        audioKey = 'greeting';
        if (isAs) {
          response = "নমস্কাৰ, মই আপোনাক সহায় কৰিবলৈ ইয়াত আছোঁ, আপুনি আজি কেনে অনুভৱ কৰিছে?";
        } else if (isMni) {
          response = "খুরুমজরি, ঐহাক্না নখোয়বু মতেং পাংনবা মফমসিদা লৈরি, অদোম ঙসি করম্না তৌরি?";
        } else if (isMiz) {
          response = "Chibai, NeuroVerse ah kan lo lawm a che, engtin nge vawiin i awm?";
        } else if (isBn) {
          response = "নমস্কার, আমি আপনাকে সাহায্য করতে এখানে আছি, আপনি আজ কেমন বোধ করছেন?";
        } else if (isHi) {
          response = "नमस्ते, मैं आपकी मदद के लिए यहाँ हूँ, आप आज कैसा महसूस कर रहे हैं?";
        } else {
          response = "Hello and welcome to NeuroVerse, I am here to help you, how are you feeling today?";
        }
      } else if (lowerText.contains('nervous') || lowerText.contains('anxious') || lowerText.contains('sad') || 
                 lowerText.contains('scared') || lowerText.contains('darr') || lowerText.contains('udas') || 
                 lowerText.contains('ভয়') || lowerText.contains('অস্থিৰ') || lowerText.contains('lungngai')) {
        audioKey = 'calm_anxiety';
        if (isAs) {
          response = "কোনো চিন্তা নকৰিব, কেতিয়াবা এনেকুৱা অস্থিৰ অনুভৱ হয়, এটা দীঘল আৰু শান্ত উশাহ লওক, সকলো ঠিকেই হ'ব।";
        } else if (isMni) {
          response = "ৱাখল ৱাবা তৌগনু, মতম মতমদা অসুম্না ফাওবা য়াঈ, নিংশিংনা শাংনা লুহৌবা লোউ, লোইনা ফগনি।";
        } else if (isMiz) {
          response = "Lungngai suh, a chang chuan hetiang hi a thleng thin, thawk la vak la, engkim a tha vek mai ang.";
        } else if (isBn) {
          response = "কোন চিন্তা করবেন না, মাঝে মাঝে এমন অস্বস্তি হয়, একটি দীর্ঘ শ্বাস নিন, সব ঠিক হয়ে যাবে।";
        } else if (isHi) {
          response = "कोई बात नहीं, कभी-कभी घबराहट होती है, एक लंबी और गहरी सांस लीजिए, सब ठीक हो जाएगा।";
        } else {
          response = "Don't worry, it is completely okay, take a deep gentle breath, everything will be fine.";
        }
      } else if (lowerText.contains('focus') || lowerText.contains('fokus') || lowerText.contains('concentrate')) {
        audioKey = 'open_focus';
        if (isAs) {
          response = "আপোনাৰ বাবে ফ'কাচ ফাইণ্ডাৰ গেম আৰম্ভ কৰিছোঁ, সম্পূৰ্ণ মনোযোগ দিয়ক!";
        } else if (isMni) {
          response = "নখোয়গীদমক ফোকস ফাইন্ডার শান্নবা হৌরে, নীংথিনা মিৎয়েং থম্মু!";
        } else if (isMiz) {
          response = "Focus Finder game kan tan e, rilru pe la han ti teh le!";
        } else if (isBn) {
          response = "আপনার জন্য ফোকাস ফাইন্ডার গেম শুরু করছি, মনোযোগ দিন!";
        } else if (isHi) {
          response = "आपके लिए फोकस फाइंडर गेम शुरू कर रही हूँ, पूरा ध्यान लगाइए!";
        } else {
          response = "Opening Focus Finder game for you, let's focus and have fun!";
        }
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speakKey(audioKey, lang: targetLang, fallbackText: response);
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          final hive = context.read<app_hive.HiveService>();
          final diff = hive.getGameDifficulty('focus_finder');
          Navigator.of(context).pop();
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => GameIntroScreen(
              title: 'Focus Finder',
              description: 'Find the odd one out\nto test your focus.',
              challengeCount: 10,
              icon: Icons.center_focus_strong,
              gameWidget: FocusFinderScreen(difficulty: diff),
            ),
          ));
        }
        return;
      } else if (lowerText.contains('pattern')) {
        audioKey = 'open_pattern';
        if (isAs) {
          response = "পেটাৰ্ন পাথ গেম আৰম্ভ কৰিছোঁ, টাইলছবোৰ মনোযোগেৰে মনত ৰাখক!";
        } else if (isMni) {
          response = "প্যাটার্ন পাথ শান্নবা হৌরে, বোতামশিং নীংথিনা নিংশিংউ!";
        } else if (isMiz) {
          response = "Pattern Path game kan tan e, tile awmdan kha ngun takin vawng reng rawh!";
        } else if (isBn) {
          response = "প্যাটার্ন পাথ গেম শুরু করছি, টাইলসগুলি মনোযোগ দিয়ে মনে রাখুন!";
        } else if (isHi) {
          response = "पैटर्न पाथ गेम शुरू कर रही हूँ, टाइल्स को ध्यान से याद रखिए!";
        } else {
          response = "Starting Pattern Path game, watch the tiles closely and remember the path!";
        }
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speakKey(audioKey, lang: targetLang, fallbackText: response);
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          final hive = context.read<app_hive.HiveService>();
          final diff = hive.getGameDifficulty('pattern_path');
          Navigator.of(context).pop();
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => GameIntroScreen(
              title: 'Pattern Game',
              description: 'Memorize the path\nand repeat it.',
              challengeCount: 6,
              icon: Icons.extension,
              gameWidget: PatternPathScreen(difficulty: diff),
            ),
          ));
        }
        return;
      } else if (lowerText.contains('game') || lowerText.contains('play') || lowerText.contains('memory') || 
                 lowerText.contains('khelna') || lowerText.contains('khel') || lowerText.contains('খেলা') || lowerText.contains('শান্নবা')) {
        audioKey = 'open_memory';
        if (isAs) {
          response = "মেম'ৰি মেচ গেম আৰম্ভ কৰিছোঁ, আপোনাৰ বাবে শুভকামনা!";
        } else if (isMni) {
          response = "মেমোরি ম্যাচ শান্নবা হৌরে, থোইদোক্না শান্নবীয়ু!";
        } else if (isMiz) {
          response = "Memory Match game kan tan e, theih tawp chhuah ang che!";
        } else if (isBn) {
          response = "মেমরি ম্যাচ গেম শুরু করছি, আপনার জন্য শুভকামনা!";
        } else if (isHi) {
          response = "मेमोरी मैच गेम शुरू कर रही हूँ, अपना सर्वश्रेष्ठ प्रयास कीजिए!";
        } else {
          response = "Starting Memory Match game for you, best of luck!";
        }
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speakKey(audioKey, lang: targetLang, fallbackText: response);
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          final hive = context.read<app_hive.HiveService>();
          final diff = hive.getGameDifficulty('memory_match');
          Navigator.of(context).pop(); // Close the bottom sheet
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => GameIntroScreen(
                title: 'Memory Game',
                description: 'Remember the objects\nand answer the questions.',
                challengeCount: 10,
                icon: Icons.psychology,
                gameWidget: MemoryMatchScreen(difficulty: diff),
              ),
            ),
          );
        }
        return; // Early return to prevent second speak call
      } else if (lowerText.contains('how are you') || lowerText.contains('kaise ho') || lowerText.contains('kemon') || lowerText.contains('kene')) {
        if (isAs) {
          response = "মই অতি ভাল আছোঁ! আপুনি আপোনাৰ মস্তিষ্কৰ ব্যায়াম কৰিবলৈ সাজু নে?";
        } else if (isMni) {
          response = "ঐহাক য়াম্না ফরে! অদোম শান্নবা হৌনবা শেম-শারে?";
        } else if (isMiz) {
          response = "Ka tha lutuk e! I thluak tihhriamna game tan i inpeih tawh em?";
        } else if (isBn) {
          response = "আমি খুব ভালো আছি! আপনি কি আপনার মস্তিষ্কের ব্যায়াম করতে প্রস্তুত?";
        } else if (isHi) {
          response = "मैं बिल्कुल ठीक हूँ! क्या आप अपने संज्ञानात्मक अभ्यासों के लिए तैयार हैं?";
        } else {
          response = "I am doing wonderful! Are you ready for your daily brain exercises?";
        }
      } else if (lowerText.contains('yes') || lowerText.contains('ready') || lowerText.contains('haan') || lowerText.contains('taiyar') || lowerText.contains('saju')) {
        if (isAs) {
          response = "বৰ ভাল! আহক আমি আৰম্ভ কৰোঁ।";
        } else if (isMni) {
          response = "য়াম্না ফরে! চৎসি হৌসিগে।";
        } else if (isMiz) {
          response = "A tha lutuk! Kan tan dawn em ni le.";
        } else if (isBn) {
          response = "খুব ভালো! চলুন শুরু করা যাক।";
        } else if (isHi) {
          response = "बहुत बढ़िया! चलिए शुरू करते हैं।";
        } else {
          response = "Awesome! Let's get started right away.";
        }
      } else {
        response = isHi
            ? "मुझे सुनाई दिया: $text। मैं आपकी मदद के लिए हमेशा यहाँ हूँ।"
            : "I heard you say: $text. I am always here to support your cognitive health.";
      }
      
      setState(() {
        _spokenText = response;
        _isListening = false;
      });
      _controller.stop();
      _controller.reset();

      if (audioKey != null) {
        await voiceService.speakKey(audioKey, lang: targetLang, fallbackText: response);
      } else {
        await voiceService.speak(response);
      }
    });
  }
  
  @override
  void dispose() {
    _controller.dispose();
    // Stop listening and speaking when the screen is closed
    final voiceService = context.read<VoiceService>();
    voiceService.stopListening();
    voiceService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C), // Dark purple/grey background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            Text(
              _isListening ? context.tr('listening') : context.tr('tap_mic_to_speak'),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 20,
              ),
            ),
            
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _startListening,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Container(
                        width: 200 + (_controller.value * 40),
                        height: 200 + (_controller.value * 40),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).primaryColor.withOpacity(0.2),
                          border: Border.all(
                            color: Theme.of(context).primaryColor.withOpacity(0.5),
                            width: 2 + (_controller.value * 4),
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).primaryColor,
                            ),
                            child: Icon(
                              Icons.mic,
                              size: 60,
                              color: _isListening ? Colors.white : Colors.white54,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            
            Text(
              context.tr('how_can_help'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _spokenText,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 40),
            
            // Sound wave graphic placeholder
            SizedBox(
              height: 60,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(20, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 4,
                    height: (index % 2 == 0) ? 20 : 40.0 * (index % 3 + 1) / 3,
                    decoration: BoxDecoration(
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
            
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
