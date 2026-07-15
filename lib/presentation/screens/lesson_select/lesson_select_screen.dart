import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_widgets.dart';

class LessonSelectScreen extends ConsumerWidget {
  final String moduleId;

  const LessonSelectScreen({super.key, required this.moduleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letters = ref.watch(moduleLettersProvider(moduleId));
    final progress = ref.watch(progressProvider);

    return Scaffold(
      backgroundColor: AppColors.bgLessons,
      appBar: AppBar(
        backgroundColor: AppColors.bgLessons,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.goNamed('modules'),
        ),
        title: const Text(
          AppStrings.chooseLesson,
          style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              fontSize: AppSizes.fontLg),
        ),
      ),
      body: KidsBackground(
        bgColor: AppColors.bgLessons,
        shapeColor: AppColors.btnSuccess,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSizes.md,
              mainAxisSpacing: AppSizes.md,
              childAspectRatio: 0.85,
            ),
            itemCount: letters.length,
            itemBuilder: (context, i) {
              final letter = letters[i];
              final isUnlocked = progress.unlockedLessons.contains(letter.id);
              final isCompleted = progress.completedLessons.contains(letter.id);
              final stars = progress.starsForLesson(letter.id);

              final Color borderColor;
              final Color bgColor;
              if (isCompleted) {
                borderColor = AppColors.borderGreen;
                bgColor = AppColors.cardGreen;
              } else if (isUnlocked) {
                borderColor = AppColors.borderBlue;
                bgColor = AppColors.cardWhite;
              } else {
                borderColor = AppColors.locked;
                bgColor = AppColors.lockedBg;
              }

              return GestureDetector(
                onTap: isUnlocked
                    ? () => context.goNamed(
                          'intro',
                          pathParameters: {'lessonId': letter.id},
                        )
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius:
                        BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                        color: borderColor, width: AppSizes.cardBorderWidth),
                    boxShadow: [
                      BoxShadow(
                        color: borderColor,
                        offset: const Offset(0, AppSizes.cardElevationOffset),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isUnlocked ? letter.tamil : '🔒',
                        style: TextStyle(
                          fontFamily:
                              isUnlocked ? 'HindMadurai' : null,
                          fontSize: isUnlocked ? 72.0 : 40.0,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? AppColors.textPrimary
                              : AppColors.locked,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isUnlocked)
                        Text(
                          letter.romanized,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: AppSizes.fontSm,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      if (isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: StarDisplay(stars: stars, size: 18),
                        ),
                    ],
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      end: const Offset(1, 1),
                      delay: Duration(milliseconds: 60 * i),
                      duration: 350.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(delay: Duration(milliseconds: 60 * i)),
              );
            },
          ),
        ),
      ),
    );
  }
}
