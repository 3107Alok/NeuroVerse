import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../core/localization/app_translations.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../games/common/game_intro_screen.dart';
import '../games/common/ner_illustrations.dart';
import '../games/memory_match/memory_match_screen.dart';
import '../games/focus_finder/focus_finder_screen.dart';
import '../games/face_recall/face_recall_screen.dart';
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
  VoiceService? _voiceService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _voiceService = context.read<VoiceService>();
    if (_spokenText.isEmpty) {
      _spokenText = context.tr('speak_now');
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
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
      } else if (lowerText.contains('face') ||
          lowerText.contains('chehra') ||
          lowerText.contains('family') ||
          lowerText.contains('photo') ||
          lowerText.contains('parivar') ||
          lowerText.contains('focus') ||
          lowerText.contains('fokus') ||
          lowerText.contains('concentrate')) {
        audioKey = 'open_face_recall';
        if (isAs) {
          response = "আপোনাৰ বাবে মুখ চিনি পোৱা খেল আৰম্ভ কৰিছোঁ, পৰিয়ালৰ ফটোবোৰ মনত পেলাওক!";
        } else if (isMni) {
          response = "নখোয়গীদমক মাইখাঙ খঙদোকউ শান্নবা হৌরে, ইমুংগী ফোতোশিং নিংশিংউ!";
        } else if (isMiz) {
          response = "Hmel Hriatrengna infiamna kan tan e, chhungkaw thlalakte hre reng rawh!";
        } else if (isBn) {
          response = "আপনার জন্য ফেস রিকল খেলা শুরু করছি, পরিবারের ছবিগুলি স্মরণ করুন!";
        } else if (isHi) {
          response = "आपके लिए चेहरा पहचानें गेम शुरू कर रही हूँ, परिवार की तस्वीरें पहचानिए!";
        } else {
          response = "Opening Face Recall game for you, let's recognize your family and friends!";
        }
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speakKey(audioKey, lang: targetLang, fallbackText: response);
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          final hive = context.read<app_hive.HiveService>();
          final diff = hive.getGameDifficulty('face_recall');
          Navigator.of(context).pop();
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => GameIntroScreen(
              title: context.tr('face_recall'),
              description: context.tr('desc_face_recall'),
              challengeCount: 5,
              icon: Icons.family_restroom_rounded,
              themeTag: context.tr('tag_family_faces'),
              visual: GameHubVisual.faceRecall,
              gameWidget: FaceRecallScreen(difficulty: diff),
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
              title: context.tr('pattern_path'),
              description: context.tr('desc_pattern_path'),
              challengeCount: 2 + diff,
              icon: Icons.extension,
              themeTag: context.tr('tag_root_bridge'),
              visual: GameHubVisual.patternPath,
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
                title: context.tr('memory_match'),
                description: context.tr('desc_memory_match'),
                challengeCount: 2 + (diff - 1),
                icon: Icons.psychology,
                themeTag: context.tr('tag_tea_estates'),
                visual: GameHubVisual.memoryMatch,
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
    _voiceService?.stopListening();
    _voiceService?.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF101A17) : const Color(0xFFF8FAF6);
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1B3B36);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final isSmall = h < 680;

            return Stack(
              children: [
                // 1. Top-Right Botanical Branch Asset (partially extending beyond screen edge)
                Positioned(
                  top: -h * 0.03,
                  right: -w * 0.05,
                  width: w * 0.62,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.38 : 0.92,
                      child: Image.asset(
                        'assets/images/voice_botanical_top_right.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // 2. Left Botanical Branch Asset (vertically along left edge, around middle section)
                Positioned(
                  top: h * 0.23,
                  left: -w * 0.14,
                  width: w * 0.48,
                  height: h * 0.50,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.38 : 0.92,
                      child: Image.asset(
                        'assets/images/voice_botanical_left.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  ),
                ),

                // 3. Right / Lower-Right Botanical Branch Asset (vertically along right edge)
                Positioned(
                  top: h * 0.35,
                  right: -w * 0.04,
                  width: w * 0.32,
                  height: h * 0.40,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: isDark ? 0.36 : 0.90,
                      child: Image.asset(
                        'assets/images/voice_botanical_right.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.centerRight,
                      ),
                    ),
                  ),
                ),

                // Responsive foreground content (positioned in front of decorative botanicals)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: h,
                        ),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.0,
                              vertical: isSmall ? 6.0 : 10.0,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // 1. Top Bar with Close and Centered NeuroVerse Branding
                                _buildTopBar(context, isDark, primaryTextColor),

                                // 2. Status Pill: "Listening..."
                                _buildStatusPill(isDark, isSmall),

                                // 3. Central Glowing Microphone
                                _buildMicrophoneArea(isSmall),

                                // 4. Grouped Prompt Title & Subtitle + Waveform
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildPromptSection(isDark, primaryTextColor, isSmall),
                                    SizedBox(height: isSmall ? 8 : 12),
                                    AnimatedBuilder(
                                      animation: _controller,
                                      builder: (context, _) => _AudioWaveform(
                                        isListening: _isListening,
                                        animationValue: _controller.value,
                                        isSmall: isSmall,
                                      ),
                                    ),
                                  ],
                                ),

                                // 5. Bottom Capsule Card: "Just speak naturally"
                                _buildBottomGuidanceCard(isDark, primaryTextColor, isSmall),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark, Color primaryTextColor) {
    final buttonBg = isDark
        ? const Color(0xFF182923)
        : const Color(0xFFE3EFE8);
    final iconColor = isDark
        ? Colors.white70
        : const Color(0xFF1B3B36);

    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close (X) button
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: buttonBg,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.close_rounded, color: iconColor, size: 22),
              tooltip: context.tr('close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // Central NeuroVerse Official App Icon & Branding
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.3 : 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/app_icon.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'NeuroVerse',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: primaryTextColor,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    context.tr('app_tagline'),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white54 : const Color(0xFF5A7268),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Balanced 44px spacer keeping NeuroVerse branding strictly centered
          const SizedBox(width: 44, height: 44),
        ],
      ),
    );
  }

  Widget _buildStatusPill(bool isDark, bool isSmall) {
    final pillBg = isDark
        ? const Color(0xFF162821)
        : const Color(0xFFE2F1E8);
    final pillBorder = isDark
        ? const Color(0xFF244438)
        : const Color(0xFFD0E8DB);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 20 : 28,
        vertical: isSmall ? 8 : 11,
      ),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: pillBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isListening ? context.tr('listening') : context.tr('ready_to_listen'),
            style: TextStyle(
              fontSize: isSmall ? 16.5 : 18.5,
              fontWeight: FontWeight.bold,
              color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF164E43),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _isListening ? context.tr('speak_now_help') : context.tr('tap_mic_to_speak'),
            style: TextStyle(
              fontSize: isSmall ? 12 : 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white60 : const Color(0xFF3D685E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicrophoneArea(bool isSmall) {
    final coreSize = isSmall ? 104.0 : 138.0;

    return GestureDetector(
      onTap: _startListening,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final pulse = _isListening ? _controller.value : 0.0;
          final outerSize = coreSize + (isSmall ? 48.0 : 84.0) + (pulse * (isSmall ? 18.0 : 26.0));
          final middleSize = coreSize + (isSmall ? 24.0 : 44.0) + (pulse * (isSmall ? 10.0 : 14.0));

          return SizedBox(
            width: outerSize,
            height: outerSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer subtle glowing halo
                Container(
                  width: outerSize,
                  height: outerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00796B).withValues(alpha: 0.16 * (1.0 - pulse * 0.4)),
                        const Color(0xFF00796B).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),

                // Middle glowing ring
                Container(
                  width: middleSize,
                  height: middleSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00796B).withValues(alpha: 0.12 + (pulse * 0.08)),
                    border: Border.all(
                      color: const Color(0xFF00796B).withValues(alpha: 0.25 + (pulse * 0.15)),
                      width: 1.5,
                    ),
                  ),
                ),

                // Central Vibrant Teal Core Button
                Container(
                  width: coreSize,
                  height: coreSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00796B), Color(0xFF004D40)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00796B).withValues(alpha: 0.38),
                        blurRadius: isSmall ? 16 : 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.mic_rounded,
                      size: isSmall ? 44 : 58,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPromptSection(bool isDark, Color primaryTextColor, bool isSmall) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr('how_can_help'),
          style: TextStyle(
            fontSize: isSmall ? 22 : 25,
            fontWeight: FontWeight.w800,
            color: primaryTextColor,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: isSmall ? 4 : 6),
        Text(
          context.tr('voice_prompt_sub'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isSmall ? 13.5 : 14.5,
            color: isDark ? Colors.white60 : const Color(0xFF5A7268),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomGuidanceCard(bool isDark, Color primaryTextColor, bool isSmall) {
    final cardBg = isDark
        ? const Color(0xFF162620)
        : const Color(0xFFE6F4EB);
    final cardBorder = isDark
        ? const Color(0xFF244438)
        : const Color(0xFFD4EBE0);

    String displayFeedback;
    if (_spokenText.isEmpty || _spokenText == '...') {
      displayFeedback = context.tr('im_listening');
    } else {
      displayFeedback = _spokenText;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isSmall ? 9 : 12,
      ),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Botanical Sprout Icon
          Container(
            padding: EdgeInsets.all(isSmall ? 6 : 7),
            decoration: BoxDecoration(
              color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.25 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.spa_rounded,
              size: isSmall ? 18 : 20,
              color: const Color(0xFF00796B),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr('speak_naturally'),
                  style: TextStyle(
                    fontSize: isSmall ? 12.5 : 13.5,
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  displayFeedback,
                  style: TextStyle(
                    fontSize: isSmall ? 11.5 : 12.5,
                    color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF3D685E),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Symmetrical animated audio waveform matching the reference design.
class _AudioWaveform extends StatelessWidget {
  final bool isListening;
  final double animationValue;
  final bool isSmall;

  const _AudioWaveform({
    required this.isListening,
    required this.animationValue,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = const Color(0xFF00796B).withValues(alpha: isListening ? 0.55 : 0.28);
    const int count = 23;
    final barHeight = isSmall ? 32.0 : 44.0;
    final maxCenterHeight = isSmall ? 28.0 : 40.0;
    const double minOuterHeight = 6.0;

    return SizedBox(
      height: barHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(count, (index) {
          // Distance from center (0 at center, 1 at edge)
          final distanceFromCenter = (index - (count / 2).floor()).abs() / (count / 2);
          final baseHeight = minOuterHeight + (maxCenterHeight - minOuterHeight) * (1.0 - distanceFromCenter);

          // Subtle animated oscillation when listening
          double dynamicHeight = baseHeight;
          if (isListening) {
            final wave = math.sin((animationValue * 2 * math.pi) + (index * 0.45));
            dynamicHeight = (baseHeight * (0.75 + (wave * 0.25))).clamp(5.0, barHeight);
          }

          return Container(
            margin: EdgeInsets.symmetric(horizontal: isSmall ? 1.8 : 2.2),
            width: isSmall ? 3.0 : 3.6,
            height: dynamicHeight,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}
