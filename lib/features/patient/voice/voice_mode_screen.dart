import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/voice_service.dart';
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
  String _spokenText = 'Speak now...';
  bool _isListening = false;
  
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
      
      String response = "I'm sorry, I didn't catch that. Could you repeat?";
      final lowerText = text.toLowerCase();
      
      if (lowerText.contains('hello') || lowerText.contains('hi') || lowerText.contains('namaste')) {
        response = "Hello! Namaste! Main yahan aapki madad ke liye hoon. Aap aaj kaisa mehsoos kar rahe hain?";
      } else if (lowerText.contains('nervous') || lowerText.contains('anxious') || lowerText.contains('sad') || lowerText.contains('not feeling well') || lowerText.contains('scared') || lowerText.contains('darr') || lowerText.contains('udas')) {
        response = "I'm so sorry you're feeling this way. Koi baat nahi, kabhi kabhi ghabrahat hoti hai. Ek lambi saans lijiye. Maine aapke caregiver ko message bhej diya hai.";
      } else if (lowerText.contains('focus') || lowerText.contains('fokus')) {
        response = "Aapke liye Focus Finder game khol rahi hoon. Dhyan lagayiye!";
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speak(response);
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
        response = "Pattern game khol rahi hoon. Yaad rakhne ki koshish karein!";
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speak(response);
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
      } else if (lowerText.contains('game') || lowerText.contains('play') || lowerText.contains('memory') || lowerText.contains('khelna') || lowerText.contains('khel')) {
        response = "Zaroor! Main Memory Game shuru kar rahi hoon. Best of luck!";
        setState(() { _spokenText = response; _isListening = false; });
        _controller.stop(); _controller.reset();
        await voiceService.speak(response);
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
        
      } else if (lowerText.contains('how are you') || lowerText.contains('kaise ho')) {
        response = "Main bilkul theek hoon! Kya aap apne cognitive exercises ke liye taiyar hain?";
      } else if (lowerText.contains('yes') || lowerText.contains('ready') || lowerText.contains('haan') || lowerText.contains('taiyar')) {
        response = "Bahut badhiya! Chaliye shuru karte hain.";
      } else {
        response = "Mujhe sunai diya: $text. Main abhi seekh rahi hoon, par maine aapke caregiver ke liye ye note kar liya hai.";
      }
      
      setState(() {
        _spokenText = response;
        _isListening = false;
      });
      _controller.stop();
      _controller.reset();
      
      // Speak the response
      await voiceService.speak(response);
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
              _isListening ? 'Listening...' : 'Tap mic to speak',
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
            
            const Text(
              'How can I help you?',
              style: TextStyle(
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
