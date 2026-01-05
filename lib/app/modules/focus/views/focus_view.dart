import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/focus_controller.dart' hide AppColors;
import '../../../core/theme/app_theme.dart';
import 'dart:math' as math;

class FocusView extends StatelessWidget {
  const FocusView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FocusController());

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withOpacity(0.05),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Expanded(
                      child: Text(
                        '🎯 Focus Mode',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showSettings(context, controller),
                      icon: const Icon(Icons.settings_rounded),
                    ),
                  ],
                ),
              ),

              // Session Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StatBadge(
                      icon: '🔥',
                      value: '${controller.completedSessions.value}',
                      label: 'sessions',
                    ),
                    const SizedBox(width: 20),
                    _StatBadge(
                      icon: '⏱️',
                      value: '${controller.totalFocusMinutesToday.value}',
                      label: 'minutes',
                    ),
                  ],
                )),
              ),

              const SizedBox(height: 40),

              // Timer
              Expanded(
                child: Center(
                  child: Obx(() => _buildTimer(context, controller)),
                ),
              ),

              // Selected Task
              Obx(() => controller.selectedTaskTitle.value != null
                  ? Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.task_alt_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Working on: ${controller.selectedTaskTitle.value}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: controller.clearSelectedTask,
                            child: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textTertiary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink()),

              const SizedBox(height: 20),

              // Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Obx(() => _buildControls(controller)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimer(BuildContext context, FocusController controller) {
    final size = MediaQuery.of(context).size.width * 0.7;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // State Label
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: controller.stateColor,
          ),
          child: Text(controller.stateLabel),
        ),
        const SizedBox(height: 30),
        
        // Circular Timer
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: controller.stateColor.withOpacity(0.1),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              // Progress arc
              SizedBox(
                width: size - 30,
                height: size - 30,
                child: CustomPaint(
                  painter: _TimerPainter(
                    progress: controller.progress,
                    color: controller.stateColor,
                    backgroundColor: AppColors.surfaceVariant,
                  ),
                ),
              ),
              // Time display
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    controller.formattedTime,
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w300,
                      color: AppColors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (controller.state.value == FocusState.focus)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isCompleted = index < (controller.completedSessions.value % 4);
                          final isCurrent = index == (controller.completedSessions.value % 4);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted
                                    ? controller.stateColor
                                    : isCurrent
                                        ? controller.stateColor.withOpacity(0.5)
                                        : AppColors.surfaceVariant,
                                border: isCurrent
                                    ? Border.all(color: controller.stateColor, width: 2)
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(FocusController controller) {
    if (controller.state.value == FocusState.idle) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.startFocus,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Start Focus',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _QuickActionButton(
                icon: Icons.coffee_rounded,
                label: 'Short Break',
                onTap: controller.startShortBreak,
              ),
              const SizedBox(width: 16),
              _QuickActionButton(
                icon: Icons.self_improvement_rounded,
                label: 'Long Break',
                onTap: controller.startLongBreak,
              ),
            ],
          ),
        ],
      );
    }

    // Running or paused state
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset button
        _CircleButton(
          icon: Icons.refresh_rounded,
          onTap: controller.resetTimer,
          color: AppColors.textTertiary,
        ),
        const SizedBox(width: 24),
        // Play/Pause button
        GestureDetector(
          onTap: controller.isRunning.value
              ? controller.pauseTimer
              : controller.resumeTimer,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: controller.stateColor,
              boxShadow: [
                BoxShadow(
                  color: controller.stateColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              controller.isRunning.value
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 24),
        // Skip button
        _CircleButton(
          icon: Icons.skip_next_rounded,
          onTap: () {
            controller.resetTimer();
            if (controller.state.value == FocusState.focus) {
              controller.startShortBreak();
            } else {
              controller.startFocus();
            }
          },
          color: AppColors.textTertiary,
        ),
      ],
    );
  }

  void _showSettings(BuildContext context, FocusController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '⚙️ Focus Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            _SettingSlider(
              label: 'Focus duration',
              value: controller.focusDuration.value,
              min: 5,
              max: 60,
              unit: 'min',
              onChanged: (value) => controller.focusDuration.value = value.toInt(),
            ),
            const SizedBox(height: 16),
            _SettingSlider(
              label: 'Short break',
              value: controller.shortBreakDuration.value,
              min: 1,
              max: 15,
              unit: 'min',
              onChanged: (value) => controller.shortBreakDuration.value = value.toInt(),
            ),
            const SizedBox(height: 16),
            _SettingSlider(
              label: 'Long break',
              value: controller.longBreakDuration.value,
              min: 10,
              max: 30,
              unit: 'min',
              onChanged: (value) => controller.longBreakDuration.value = value.toInt(),
            ),
            const SizedBox(height: 16),
            _SettingSlider(
              label: 'Sessions until long break',
              value: controller.sessionsUntilLongBreak.value,
              min: 2,
              max: 6,
              unit: '',
              onChanged: (value) => controller.sessionsUntilLongBreak.value = value.toInt(),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }
}

// Timer Painter for custom arc
class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _TimerPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 12.0;

    // Background arc
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) {
    return progress != oldDelegate.progress || color != oldDelegate.color;
  }
}

// Stat Badge Widget
class _StatBadge extends StatelessWidget {
  final String icon;
  final String value;
  final String label;

  const _StatBadge({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Quick Action Button Widget
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Circle Button Widget
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceVariant,
        ),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }
}

// Setting Slider Widget
class _SettingSlider extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final String unit;
  final ValueChanged<double> onChanged;

  const _SettingSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '$value$unit',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surfaceVariant,
            thumbColor: AppColors.primary,
            trackHeight: 6,
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
