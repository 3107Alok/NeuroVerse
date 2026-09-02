import 'package:flutter/material.dart';

class GameResultsScreen extends StatefulWidget {
  final int totalChallenges;
  final int completedChallenges;
  final double accuracy;
  final Widget nextLevelWidget;
  final int? currentLevel;
  final int? nextLevel;

  const GameResultsScreen({
    super.key,
    required this.totalChallenges,
    required this.completedChallenges,
    required this.accuracy,
    required this.nextLevelWidget,
    this.currentLevel,
    this.nextLevel,
  });

  @override
  State<GameResultsScreen> createState() => _GameResultsScreenState();
}

class _GameResultsScreenState extends State<GameResultsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _trophyController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _trophyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.elasticOut),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _trophyController, curve: Curves.easeInOut),
    );

    _trophyController.forward();
  }

  @override
  void dispose() {
    _trophyController.dispose();
    super.dispose();
  }

  String _getPerformanceRating(double acc) {
    if (acc >= 0.85) return '⭐⭐⭐ Excellent!';
    if (acc >= 0.65) return '⭐⭐ Good Job!';
    if (acc >= 0.40) return '⭐ Well Played!';
    return '💪 Keep Practicing!';
  }

  Color _getAccuracyColor(double acc) {
    if (acc >= 0.75) return Colors.green.shade600;
    if (acc >= 0.50) return Colors.blue.shade600;
    return Colors.orange.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLevelUp = widget.nextLevel != null && widget.currentLevel != null && widget.nextLevel! > widget.currentLevel!;
    final isCalibrated = widget.nextLevel != null && widget.currentLevel != null && widget.nextLevel! < widget.currentLevel!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),

              // Celebratory Trophy Animation
              Center(
                child: ScaleTransition(
                  scale: _scaleAnimation,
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
                                color: Colors.amber.withOpacity(0.15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.amber.withOpacity(0.2),
                                    blurRadius: 24,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      // Trophy Icon with circle border
                      Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.amber.shade50,
                          border: Border.all(color: Colors.amber.shade300, width: 2),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 50,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Title & Subtitle
              Text(
                'Great Work!',
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Level completed successfully',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Level Status Banner
              if (widget.currentLevel != null && widget.nextLevel != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isLevelUp 
                        ? Colors.green.shade50 
                        : (isCalibrated ? Colors.orange.shade50 : Colors.blue.shade50),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isLevelUp 
                          ? Colors.green.shade200 
                          : (isCalibrated ? Colors.orange.shade200 : Colors.blue.shade200),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isLevelUp 
                            ? Icons.arrow_circle_up_rounded 
                            : (isCalibrated ? Icons.tune_rounded : Icons.check_circle_outline_rounded),
                        color: isLevelUp 
                            ? Colors.green.shade700 
                            : (isCalibrated ? Colors.orange.shade700 : Colors.blue.shade700),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isLevelUp
                            ? 'Level Up! Advanced to Level ${widget.nextLevel}'
                            : (isCalibrated
                                ? 'Calibrated: Next is Level ${widget.nextLevel}'
                                : 'Level ${widget.currentLevel} Mastered!'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isLevelUp 
                              ? Colors.green.shade800 
                              : (isCalibrated ? Colors.orange.shade800 : Colors.blue.shade800),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Modern Clean Stats Card (No meaningless challenges 2, 2)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    if (widget.currentLevel != null) ...[
                      _buildStatRow(
                        icon: Icons.military_tech_outlined,
                        iconColor: Colors.purple,
                        label: 'Current Level',
                        value: 'Level ${widget.currentLevel}',
                      ),
                      const Divider(height: 22),
                    ],
                    _buildStatRow(
                      icon: Icons.track_changes_rounded,
                      iconColor: _getAccuracyColor(widget.accuracy),
                      label: 'Accuracy',
                      value: '${(widget.accuracy * 100).toInt()}%',
                      valueColor: _getAccuracyColor(widget.accuracy),
                    ),
                    const Divider(height: 22),
                    _buildStatRow(
                      icon: Icons.star_outline_rounded,
                      iconColor: Colors.amber.shade700,
                      label: 'Performance',
                      value: _getPerformanceRating(widget.accuracy),
                    ),
                    if (widget.nextLevel != null) ...[
                      const Divider(height: 22),
                      _buildStatRow(
                        icon: Icons.forward_rounded,
                        iconColor: theme.primaryColor,
                        label: 'Next Target',
                        value: 'Level ${widget.nextLevel}',
                      ),
                    ],
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Bottom Action Buttons (Always fits on screen without scrolling)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text('Return Home', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => widget.nextLevelWidget),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 1,
                      ),
                      child: const Text(
                        'Next Level',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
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
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
