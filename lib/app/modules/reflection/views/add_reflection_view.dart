import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reflection_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_pages.dart';

/// A wrapper view that opens the reflection form immediately.
/// This allows navigation to the "add reflection" route from anywhere in the app.
class AddReflectionView extends StatefulWidget {
  const AddReflectionView({super.key});

  @override
  State<AddReflectionView> createState() => _AddReflectionViewState();
}

class _AddReflectionViewState extends State<AddReflectionView> {
  late ReflectionController controller;
  
  @override
  void initState() {
    super.initState();
    // Ensure controller exists
    controller = Get.put(ReflectionController());
    
    // Show the reflection form modal after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showReflectionForm();
    });
  }

  void _showReflectionForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ReflectionFormSheet(controller: controller),
    ).then((_) {
      // After modal closes, go back or to reflection view
      if (Get.previousRoute.isNotEmpty) {
        Get.back();
      } else {
        Get.offNamed(Routes.reflection);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

/// Reflection Form Sheet Widget - allows creating/editing daily reflections
class _ReflectionFormSheet extends StatelessWidget {
  final ReflectionController controller;

  const _ReflectionFormSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppColors.surface,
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
                color: AppColors.textTertiary.withOpacity(0.3),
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
                  icon: const Icon(Icons.close, color: AppColors.textTertiary),
                ),
              ],
            ),
          ),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mood Selection
                  const Text(
                    'How are you feeling today?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: MoodLevel.values.map((mood) {
                      final isSelected = controller.formMood.value == mood;
                      return GestureDetector(
                        onTap: () => controller.formMood.value = mood,
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.15)
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  mood.emoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mood.label,
                              style: TextStyle(
                                fontSize: 11,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textTertiary,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )),

                  const SizedBox(height: 24),

                  // Energy Level
                  const Text(
                    'Energy Level',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Row(
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () => controller.formEnergyLevel.value = index + 1,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(
                            index < controller.formEnergyLevel.value
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 32,
                            color: index < controller.formEnergyLevel.value
                                ? AppColors.warning
                                : AppColors.textTertiary,
                          ),
                        ),
                      );
                    }),
                  )),

                  const SizedBox(height: 24),

                  // Gratitude
                  _buildTextField(
                    controller: controller.gratitudeController,
                    label: '🙏 What are you grateful for?',
                    hint: 'Three things I\'m grateful for today...',
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  // Wins
                  _buildTextField(
                    controller: controller.winController,
                    label: '🏆 Today\'s Wins',
                    hint: 'What went well today?',
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  // Learnings
                  _buildTextField(
                    controller: controller.learnedController,
                    label: '💡 What did you learn?',
                    hint: 'Any insights or lessons?',
                    maxLines: 2,
                  ),

                  const SizedBox(height: 16),

                  // Improvements
                  _buildTextField(
                    controller: controller.improvementController,
                    label: '🎯 What could be better?',
                    hint: 'Areas for improvement...',
                    maxLines: 2,
                  ),

                  const SizedBox(height: 24),

                  // Life Area Ratings
                  const Text(
                    'Rate your life areas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...LifeArea.values.map((area) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Text(
                          area.emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 100,
                          child: Text(
                            area.label,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Obx(() => Row(
                          children: List.generate(5, (index) {
                            final rating = controller.formLifeAreaRatings[area] ?? 3;
                            return GestureDetector(
                              onTap: () => controller.setLifeAreaRating(area, index + 1),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Icon(
                                  index < rating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 24,
                                  color: index < rating
                                      ? AppColors.primary
                                      : AppColors.textTertiary,
                                ),
                              ),
                            );
                          }),
                        )),
                      ],
                    ),
                  )),

                  const SizedBox(height: 16),

                  // Freeform notes
                  _buildTextField(
                    controller: controller.freeformController,
                    label: '📝 Additional Notes',
                    hint: 'Anything else on your mind?',
                    maxLines: 3,
                  ),

                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.saveReflection();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Save Reflection',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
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
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}
