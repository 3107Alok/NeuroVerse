import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../core/localization/app_translations.dart';

class GameResultsScreen extends StatefulWidget {
  final int totalChallenges;
  final int completedChallenges;
  final double accuracy;
  final Widget nextLevelWidget;
  final int? currentLevel;
  final int? nextLevel;
  final String? gameId;
  final String? audioKey;
  final String? patientId;
  final String? patientName;

  const GameResultsScreen({
    super.key,
    required this.totalChallenges,
    required this.completedChallenges,
    required this.accuracy,
    required this.nextLevelWidget,
    this.currentLevel,
    this.nextLevel,
    this.gameId,
    this.audioKey,
    this.patientId,
    this.patientName,
  });

  @override
  State<GameResultsScreen> createState() => _GameResultsScreenState();
}

class _ConfettiParticle {
  final double angle;
  final double speed;
  final double length;
  final double width;
  final Color color;
  final double flipSpeed;
  final double swaySpeed;
  final double swayMagnitude;
  final double gravity;
  final double delay;
  final bool isCircle;

  _ConfettiParticle({
    required this.angle,
    required this.speed,
    required this.length,
    required this.width,
    required this.color,
    required this.flipSpeed,
    required this.swaySpeed,
    required this.swayMagnitude,
    required this.gravity,
    required this.delay,
    required this.isCircle,
  });
}

class _GameResultsScreenState extends State<GameResultsScreen> with TickerProviderStateMixin {
  late AnimationController _trophyController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  late AnimationController _confettiController;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _trophyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.elasticOut),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.06).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.easeInOut),
    );

    // Confetti party popper strip animation controller
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _initConfettiParticles();

    // Trigger animations in sequence
    _trophyController.forward();
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _confettiController.forward(from: 0.0);
      }
    });

    // Speak victory announcement with pre-recorded neural voice
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _speakResultVoice();
      }
    });
  }

  void _speakResultVoice() {
    try {
      AppProvider? appProvider;
      VoiceService? voice;
      try {
        appProvider = context.read<AppProvider>();
      } catch (_) {}
      try {
        voice = context.read<VoiceService>();
      } catch (_) {}

      if (voice == null) return;

      final lang = appProvider?.voiceLanguage ?? appProvider?.userLanguage ?? 'hi';
      final cleanLang = AppTranslations.normalizeLangCode(lang);

      String audioKey = widget.audioKey ?? '';
      if (audioKey.isEmpty && widget.gameId != null) {
        final gId = widget.gameId!.toLowerCase();
        if (gId.contains('match')) {
          audioKey = 'match_win';
        } else if (gId.contains('pattern')) {
          audioKey = 'pattern_win';
        } else if (gId.contains('face')) {
          audioKey = 'face_win';
        } else {
          audioKey = 'talk_praise';
        }
      }
      if (audioKey.isEmpty) {
        audioKey = 'match_win';
      }

      final fallbackText = AppTranslations.get(cleanLang, 'great_work');
      voice.speakKey(
        audioKey,
        lang: lang,
        fallbackText: fallbackText,
      );
    } catch (e) {
      debugPrint("GameResultsScreen: Error playing victory voice: $e");
    }
  }

  void _initConfettiParticles() {
    final random = Random(42);
    final colors = [
      const Color(0xFF00796B), // Emerald
      const Color(0xFF26A69A), // Teal
      const Color(0xFFFFB300), // Gold
      const Color(0xFFFF7043), // Tangerine
      const Color(0xFFE91E63), // Pink
      const Color(0xFF9C27B0), // Violet
      const Color(0xFF29B6F6), // Sky Blue
      const Color(0xFF66BB6A), // Green
      const Color(0xFFFFCA28), // Bright Yellow
      const Color(0xFFFF5252), // Coral
    ];

    _particles = List.generate(80, (i) {
      // Fan out upward from left to right (-pi * 0.96 to -pi * 0.04)
      final angle = -pi * 0.96 + (random.nextDouble() * pi * 0.92);
      final speed = 1.0 + random.nextDouble() * 2.2;
      final isCircle = random.nextDouble() < 0.22;
      final length = isCircle ? 6.0 : (10.0 + random.nextDouble() * 12.0); // strip length
      final width = isCircle ? 6.0 : (3.5 + random.nextDouble() * 3.0);   // strip thickness
      final color = colors[random.nextInt(colors.length)];
      final flipSpeed = 2.0 + random.nextDouble() * 5.0;
      final swaySpeed = 1.5 + random.nextDouble() * 3.0;
      final swayMagnitude = 16.0 + random.nextDouble() * 32.0;
      final gravity = 1.2 + random.nextDouble() * 1.5;
      final delay = random.nextDouble() * 0.16;

      return _ConfettiParticle(
        angle: angle,
        speed: speed,
        length: length,
        width: width,
        color: color,
        flipSpeed: flipSpeed,
        swaySpeed: swaySpeed,
        swayMagnitude: swayMagnitude,
        gravity: gravity,
        delay: delay,
        isCircle: isCircle,
      );
    });
  }

  void _triggerPartyPopper() {
    _confettiController.reset();
    _confettiController.forward();
  }

  @override
  void dispose() {
    _trophyController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  double get _normalizedAccuracy {
    if (widget.accuracy > 1.0) {
      return (widget.accuracy / 100.0).clamp(0.0, 1.0);
    }
    return widget.accuracy.clamp(0.0, 1.0);
  }

  String _getPerformanceRating(BuildContext context, double acc) {
    if (acc >= 0.85) return context.tr('rating_excellent');
    if (acc >= 0.65) return context.tr('rating_good');
    if (acc >= 0.40) return context.tr('rating_well_played');
    return context.tr('rating_keep_practicing');
  }

  Color _getAccuracyColor(double acc) {
    if (acc >= 0.75) return Colors.green.shade600;
    if (acc >= 0.50) return Colors.blue.shade600;
    return Colors.orange.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLevelUp = widget.nextLevel != null && widget.currentLevel != null && widget.nextLevel! > widget.currentLevel!;
    final isCalibrated = widget.nextLevel != null && widget.currentLevel != null && widget.nextLevel! < widget.currentLevel!;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('game_summary'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(flex: 1),

                            // Celebratory Trophy
                            Center(
                              child: ScaleTransition(
                                scale: _scaleAnimation,
                                child: GestureDetector(
                                  onTap: _triggerPartyPopper,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Soft background glow circle
                                      AnimatedBuilder(
                                        animation: _pulseAnimation,
                                        builder: (context, child) {
                                          return Transform.scale(
                                            scale: _pulseAnimation.value,
                                            child: Container(
                                              width: 110,
                                              height: 110,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.amber.withValues(alpha: 0.15),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.amber.withValues(alpha: 0.25),
                                                    blurRadius: 28,
                                                    spreadRadius: 4,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      // Trophy Icon with layered shine
                                      Container(
                                        width: 86,
                                        height: 86,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.amber.shade800.withValues(alpha: 0.35),
                                              blurRadius: 14,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.emoji_events_rounded,
                                            size: 52,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Title & Subtitle with Audio Replay Button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    context.tr('great_work'),
                                    style: theme.textTheme.displayLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: _speakResultVoice,
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.25 : 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.volume_up_rounded,
                                      color: Color(0xFF00796B),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.tr('session_recorded'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark ? Colors.white60 : Colors.grey.shade600,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (widget.patientName != null) ...[
                              const SizedBox(height: 8),
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.25 : 0.10),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.person_outline_rounded, size: 14, color: Color(0xFF00796B)),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${widget.patientName} · ${widget.patientId ?? ""}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00796B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 16),

                            // Level Up / Level Down Banner
                            if (widget.nextLevel != null && widget.currentLevel != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isLevelUp
                                        ? [const Color(0xFF16A34A), const Color(0xFF15803D)]
                                        : isCalibrated
                                            ? [const Color(0xFFDC2626), const Color(0xFFB91C1C)]
                                            : [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isLevelUp
                                              ? Colors.green
                                              : isCalibrated
                                                  ? Colors.red
                                                  : Colors.blue)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isLevelUp ? '⬆' : isCalibrated ? '⬇' : '➡',
                                      style: const TextStyle(fontSize: 28),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isLevelUp
                                              ? 'Level Up!'
                                              : isCalibrated
                                                  ? 'Level Down'
                                                  : 'Same Level',
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        Text(
                                          'Level ${widget.currentLevel} \u2192 Level ${widget.nextLevel}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Modern Clean Stats Card (Positive Reinforcement without numeric level pressure)
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                                border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade100),
                              ),
                              child: Column(
                                children: [
                                  _buildStatRow(
                                    icon: Icons.track_changes_rounded,
                                    iconColor: _getAccuracyColor(_normalizedAccuracy),
                                    label: context.tr('accuracy_label'),
                                    value: '${(_normalizedAccuracy * 100).toInt()}%',
                                    valueColor: _getAccuracyColor(_normalizedAccuracy),
                                  ),
                                  const Divider(height: 22),
                                  _buildStatRow(
                                    icon: Icons.star_outline_rounded,
                                    iconColor: Colors.amber.shade700,
                                    label: context.tr('performance'),
                                    value: _getPerformanceRating(context, _normalizedAccuracy),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(flex: 2),

                            // Navigation Buttons
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Home Button
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                        side: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: Center(
                                        child: Text(
                                          context.tr('back_to_home'),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Play Next Level Button
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(builder: (context) => widget.nextLevelWidget),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF00796B),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        elevation: 2,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              context.tr('play_next'),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.arrow_forward_rounded, size: 18),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Confetti party popper overlay across entire screen
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confettiController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _confettiController.value,
                      particles: _particles,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : Colors.grey.shade700),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: valueColor ?? (isDark ? Colors.white : Colors.black87),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiParticle> particles;

  _ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    // Origin is located right at the trophy position (22% down from top)
    final origin = Offset(size.width / 2, size.height * 0.22);

    for (final p in particles) {
      if (progress < p.delay) continue;
      final t = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);

      // Trajectory calculation
      final blastDist = p.speed * t * (size.height * 0.38);
      final dx = cos(p.angle) * blastDist;
      final dy = sin(p.angle) * blastDist;

      // Downward gravity curve
      final gravityDrop = p.gravity * t * t * (size.height * 0.65);

      // Horizontal fluttering sway
      final sway = sin(t * p.swaySpeed * pi * 2) * p.swayMagnitude;

      final posX = origin.dx + dx + sway;
      final posY = origin.dy + dy + gravityDrop;

      // Alpha fade out near completion
      double alpha = 1.0;
      if (t > 0.72) {
        alpha = ((1.0 - t) / 0.28).clamp(0.0, 1.0);
      }
      if (alpha <= 0.0) continue;

      // Paper 3D twisting & rotation
      final flipX = cos(t * p.flipSpeed * pi * 2);
      final rotateAngle = p.angle + t * p.flipSpeed * 2.2;

      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(posX, posY);
      canvas.rotate(rotateAngle);
      canvas.scale(flipX, 1.0);

      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.width / 2, paint);
      } else {
        // Rounded ribbon strip
        final rect = Rect.fromCenter(center: Offset.zero, width: p.length, height: p.width);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
