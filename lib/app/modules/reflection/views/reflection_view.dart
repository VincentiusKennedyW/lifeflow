import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reflection_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class ReflectionView extends StatelessWidget {
  const ReflectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReflectionController());

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(context, controller),
            ),

            // Weekly Mood Chart
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildWeeklyMoodChart(context, controller),
              ),
            ),

            // Today's Reflection Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildTodayReflection(context, controller),
              ),
            ),

            // Weekly Summary (if available)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: _buildWeeklySummary(context, controller),
              ),
            ),

            // Past Reflections
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    const Text(
                      'Past Reflections',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${controller.allReflections.length} entries',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Past reflections list
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= controller.allReflections.length) return null;
                  final reflection = controller.allReflections[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _ReflectionCard(reflection: reflection),
                  );
                },
                childCount: controller.allReflections.length.clamp(0, 10),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showReflectionSheet(context, controller),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.edit_rounded, color: Colors.white),
        label: const Text(
          'Reflect',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ReflectionController controller) {
    final stats = controller.getStats();
    
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 20,
        20,
        24,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.personal.withOpacity(0.1),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '📝 Reflection',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              // Reflection streak
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.personal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✍️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      '${stats['streak']} day streak',
                      style: const TextStyle(
                        color: AppColors.personal,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('💭', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    controller.currentPrompt.value,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildWeeklyMoodChart(BuildContext context, ReflectionController controller) {
    final trend = controller.getWeeklyMoodTrend();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Week\'s Mood',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final dayData = trend[index];
              final mood = dayData['mood'] as MoodLevel?;
              final hasReflection = dayData['hasReflection'] as bool;
              final isToday = index == 6;
              
              return Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: hasReflection
                          ? mood!.color.withOpacity(0.2)
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: isToday
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        hasReflection ? mood!.emoji : '•',
                        style: TextStyle(
                          fontSize: hasReflection ? 18 : 12,
                          color: hasReflection ? null : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    days[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                      color: isToday ? AppColors.primary : AppColors.textTertiary,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayReflection(BuildContext context, ReflectionController controller) {
    final hasReflectedToday = controller.todayReflection.value != null;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: hasReflectedToday
            ? LinearGradient(
                colors: [
                  AppColors.success.withOpacity(0.1),
                  AppColors.success.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  AppColors.personal.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasReflectedToday ? AppColors.success.withOpacity(0.3) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                hasReflectedToday ? '✅ Today\'s Reflection' : '🌅 Today\'s Reflection',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (hasReflectedToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (hasReflectedToday)
            _buildReflectionSummary(controller.todayReflection.value!)
          else
            Column(
              children: [
                const Text(
                  'Take a moment to reflect on your day. How are you feeling? What went well?',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showReflectionSheet(context, controller),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Start Reflecting',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildReflectionSummary(dynamic reflection) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mood and Energy Row
        Row(
          children: [
            _InfoChip(
              emoji: reflection.mood.emoji,
              label: reflection.mood.label,
              color: reflection.mood.color,
            ),
            const SizedBox(width: 10),
            _InfoChip(
              emoji: '⚡',
              label: 'Energy: ${reflection.energyLevel}/5',
              color: AppColors.hobbies,
            ),
          ],
        ),
        if (reflection.gratitude != null && reflection.gratitude!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _ReflectionField(
            icon: '🙏',
            title: 'Grateful for',
            content: reflection.gratitude!,
          ),
        ],
        if (reflection.win != null && reflection.win!.isNotEmpty) ...[
          const SizedBox(height: 10),
          _ReflectionField(
            icon: '🏆',
            title: 'Today\'s win',
            content: reflection.win!,
          ),
        ],
      ],
    );
  }

  Widget _buildWeeklySummary(BuildContext context, ReflectionController controller) {
    final summary = controller.getWeeklySummary();
    if (summary == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.warmGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.hobbies.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('📊', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Text(
                'Weekly Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryStatItem(
                value: '${summary.tasksCompleted}',
                label: 'Tasks Done',
                icon: '✅',
              ),
              _SummaryStatItem(
                value: '${summary.habitsCompleted}',
                label: 'Habits',
                icon: '🔄',
              ),
              _SummaryStatItem(
                value: _getMoodEmoji(summary.averageMood),
                label: 'Avg Mood',
                icon: '',
              ),
            ],
          ),
          if (summary.topWins.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              '🏆 Top Wins',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ...summary.topWins.map((win) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Text('• ', style: TextStyle(color: Colors.white)),
                  Expanded(
                    child: Text(
                      win,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  String _getMoodEmoji(double avgMood) {
    if (avgMood >= 4) return '😄';
    if (avgMood >= 3) return '🙂';
    if (avgMood >= 2) return '😐';
    if (avgMood >= 1) return '😔';
    return '😢';
  }

  void _showReflectionSheet(BuildContext context, ReflectionController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ReflectionFormSheet(controller: controller),
    );
  }
}

// Info Chip Widget
class _InfoChip extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;

  const _InfoChip({
    required this.emoji,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// Reflection Field Widget
class _ReflectionField extends StatelessWidget {
  final String icon;
  final String title;
  final String content;

  const _ReflectionField({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Summary Stat Item Widget
class _SummaryStatItem extends StatelessWidget {
  final String value;
  final String label;
  final String icon;

  const _SummaryStatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          icon.isEmpty ? value : icon,
          style: const TextStyle(fontSize: 24),
        ),
        if (icon.isNotEmpty)
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// Reflection Card Widget
class _ReflectionCard extends StatelessWidget {
  final dynamic reflection;

  const _ReflectionCard({required this.reflection});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                reflection.mood.emoji,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(reflection.date),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        reflection.mood.label,
                        style: TextStyle(
                          color: reflection.mood.color,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Text(' • ', style: TextStyle(color: AppColors.textTertiary)),
                      Text(
                        '⚡ ${reflection.energyLevel}/5',
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          if (reflection.gratitude != null || reflection.win != null) ...[
            const SizedBox(height: 12),
            if (reflection.win != null)
              Text(
                '🏆 ${reflection.win}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }
}

// Reflection Form Sheet
class _ReflectionFormSheet extends StatelessWidget {
  final ReflectionController controller;

  const _ReflectionFormSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Text(
                  '✨ Daily Reflection',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mood Selection
                  const Text(
                    'How are you feeling?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: MoodLevel.values.map((mood) {
                      final isSelected = controller.formMood.value == mood;
                      return GestureDetector(
                        onTap: () => controller.formMood.value = mood,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? mood.color.withOpacity(0.2)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(color: mood.color, width: 2)
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                mood.emoji,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mood.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                  color: isSelected ? mood.color : AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )),
                  const SizedBox(height: 24),
                  
                  // Energy Level
                  const Text(
                    'Energy level',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(5, (index) {
                      final level = index + 1;
                      final isSelected = controller.formEnergyLevel.value >= level;
                      return GestureDetector(
                        onTap: () => controller.formEnergyLevel.value = level,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.hobbies.withOpacity(0.2)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '⚡',
                              style: TextStyle(
                                fontSize: 20,
                                color: isSelected ? null : Colors.grey.withOpacity(0.3),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  )),
                  const SizedBox(height: 24),
                  
                  // Gratitude
                  _buildTextField(
                    controller: controller.gratitudeController,
                    label: '🙏 What are you grateful for today?',
                    hint: 'Something that made you smile...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  
                  // Win
                  _buildTextField(
                    controller: controller.winController,
                    label: '🏆 What was your win today?',
                    hint: 'No matter how small...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  
                  // Learned
                  _buildTextField(
                    controller: controller.learnedController,
                    label: '📚 What did you learn?',
                    hint: 'A new insight or skill...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  
                  // Improvement
                  _buildTextField(
                    controller: controller.improvementController,
                    label: '🌱 What could you improve?',
                    hint: 'No judgment, just growth...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  
                  // Freeform
                  _buildTextField(
                    controller: controller.freeformController,
                    label: '💭 Anything else on your mind?',
                    hint: 'Free space for thoughts...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 24),
                  
                  // Life Area Ratings
                  const Text(
                    '🎯 Rate your life areas today',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...LifeArea.values.map((area) => _buildLifeAreaRating(area)),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          // Save Button
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await controller.saveReflection();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Save Reflection',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  Widget _buildLifeAreaRating(LifeArea area) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(area.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              area.label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Obx(() {
            final rating = controller.formLifeAreaRatings[area] ?? 0;
            return Row(
              children: List.generate(5, (index) {
                final starIndex = index + 1;
                return GestureDetector(
                  onTap: () => controller.setLifeAreaRating(area, starIndex),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      starIndex <= rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 24,
                      color: starIndex <= rating
                          ? area.color
                          : AppColors.textTertiary,
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}
