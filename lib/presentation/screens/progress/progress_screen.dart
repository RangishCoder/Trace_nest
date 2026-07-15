import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_widgets.dart';
import '../../../data/models/progress_model.dart';
import '../../../domain/entities/letter_entity.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final uyirLetters = ref.watch(moduleLettersProvider('uyir'));
    final meiLetters = ref.watch(moduleLettersProvider('mei'));
    final minutes = (progress.totalPracticeSeconds / 60).floor();

    return Scaffold(
      backgroundColor: AppColors.bgProgress,
      appBar: AppBar(
        backgroundColor: AppColors.bgProgress,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.goNamed('home'),
        ),
        title: const Text(
          AppStrings.progressTitle,
          style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              fontSize: AppSizes.fontLg),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          // Stats row 1
          Row(
            children: [
              _StatCard(
                emoji: '⭐',
                label: AppStrings.starsEarned,
                value: '${progress.totalStars}',
                borderColor: AppColors.borderAmber,
                bgColor: AppColors.cardYellow,
              )
                  .animate()
                  .slideX(begin: -0.3, end: 0, duration: 400.ms)
                  .fadeIn(),
              const SizedBox(width: AppSizes.sm),
              _StatCard(
                emoji: '📖',
                label: AppStrings.lettersLearned,
                value: '${progress.completedLessons.length}',
                borderColor: AppColors.borderBlue,
                bgColor: AppColors.cardBlue,
              )
                  .animate()
                  .slideX(begin: 0.3, end: 0, duration: 400.ms)
                  .fadeIn(),
            ],
          ),

          const SizedBox(height: AppSizes.sm),

          // Stats row 2
          Row(
            children: [
              _StatCard(
                emoji: '🎯',
                label: AppStrings.accuracy,
                value: '${progress.averageAccuracy.round()}%',
                borderColor: AppColors.borderGreen,
                bgColor: AppColors.cardGreen,
              )
                  .animate()
                  .slideX(
                      begin: -0.3, end: 0, delay: 100.ms, duration: 400.ms)
                  .fadeIn(delay: 100.ms),
              const SizedBox(width: AppSizes.sm),
              _StatCard(
                emoji: '⏱️',
                label: AppStrings.practiceTime,
                value: '$minutes ${AppStrings.minutes}',
                borderColor: AppColors.borderPurple,
                bgColor: AppColors.cardPink,
              )
                  .animate()
                  .slideX(
                      begin: 0.3, end: 0, delay: 100.ms, duration: 400.ms)
                  .fadeIn(delay: 100.ms),
            ],
          ),

          const SizedBox(height: AppSizes.lg),

          // Badges
          if (progress.badgesEarned > 0) ...[
            const Text(
              '🏅 Badges Earned',
              style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: AppSizes.fontLg,
                  fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSizes.sm),
            Wrap(
              spacing: AppSizes.sm,
              runSpacing: AppSizes.sm,
              children: List.generate(
                progress.badgesEarned,
                (i) => Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.accentStar,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.borderAmber, width: 3),
                    boxShadow: const [
                      BoxShadow(
                          color: AppColors.borderAmber,
                          offset: Offset(0, 4),
                          blurRadius: 0)
                    ],
                  ),
                  child: const Center(
                      child: Text('🏅', style: TextStyle(fontSize: 30))),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.lg),
          ],

          // Vowels Progress
          const Text(
            '🌟 உயிரெழுத்துக்கள் (Vowels)',
            style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: AppSizes.fontLg,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: AppSizes.sm),
          ..._buildLetterProgressList(uyirLetters, progress),

          const SizedBox(height: AppSizes.lg),

          // Consonants Progress
          const Text(
            '🎯 மெய்யெழுத்துக்கள் (Consonants)',
            style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: AppSizes.fontLg,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: AppSizes.sm),
          ..._buildLetterProgressList(meiLetters, progress),

          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }

  List<Widget> _buildLetterProgressList(
      List<LetterEntity> letters, ProgressModel progress) {
    return letters.asMap().entries.map((entry) {
      final i = entry.key;
      final letter = entry.value;
      final isCompleted = progress.completedLessons.contains(letter.id);
      final isUnlocked = progress.unlockedLessons.contains(letter.id);
      final acc = progress.accuracyMap[letter.id];
      final stars = progress.starsForLesson(letter.id);

      return Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.sm),
        child: KidsCard(
          borderColor: isCompleted
              ? AppColors.borderGreen
              : isUnlocked
                  ? AppColors.borderBlue
                  : AppColors.locked,
          bgColor: isCompleted
              ? AppColors.cardGreen
              : isUnlocked
                  ? AppColors.cardWhite
                  : AppColors.lockedBg,
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Text(
                  isUnlocked ? letter.tamil : '🔒',
                  style: const TextStyle(
                    fontFamily: 'HindMadurai',
                    fontSize: AppSizes.letterSm,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUnlocked ? letter.romanized : 'Locked',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: AppSizes.fontMd,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (acc != null) ...[
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: acc / 100,
                          minHeight: 10,
                          backgroundColor: AppColors.traceDot,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.btnSuccess),
                        ),
                      ),
                      Text(
                        '${acc.round()}% accuracy',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: AppSizes.fontXs,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              StarDisplay(stars: stars, size: 20),
            ],
          ),
        )
            .animate()
            .slideX(
              begin: 0.2,
              end: 0,
              delay: Duration(milliseconds: 50 * i),
              duration: 300.ms,
            )
            .fadeIn(delay: Duration(milliseconds: 50 * i)),
      );
    }).toList();
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color borderColor;
  final Color bgColor;

  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
    required this.borderColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: KidsCard(
        borderColor: borderColor,
        bgColor: bgColor,
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: AppSizes.fontXl,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: AppSizes.fontXs,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
