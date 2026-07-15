import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';
import '../../providers/progress_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);

    return Scaffold(
      body: KidsBackground(
        bgColor: AppColors.bgHome,
        shapeColor: AppColors.btnPrimary,
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: AppSizes.lg),

                    // Stars counter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        KidsCard(
                          borderColor: AppColors.borderAmber,
                          bgColor: AppColors.cardYellow,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                            vertical: AppSizes.xs,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: AppColors.accentStar, size: 28),
                              const SizedBox(width: 6),
                              Text(
                                '${progress.totalStars}',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: AppSizes.fontLg,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms),

                    const SizedBox(height: AppSizes.xxl),

                    // Logo
                    Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: AppColors.btnPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_stories_rounded,
                          color: AppColors.textOnDark, size: 60),
                    ).animate().scale(
                          begin: const Offset(0, 0),
                          end: const Offset(1, 1),
                          duration: 500.ms,
                          curve: Curves.elasticOut,
                        ),

                    const SizedBox(height: AppSizes.lg),

                    const Text(
                      AppStrings.appName,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: AppColors.btnPrimary,
                        letterSpacing: -0.5,
                      ),
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                    const SizedBox(height: AppSizes.xs),

                    const Text(
                      AppStrings.appTagline,
                      style: TextStyle(
                        fontFamily: 'HindMadurai',
                        fontSize: AppSizes.fontMd,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 300.ms, duration: 400.ms),

                    const SizedBox(height: AppSizes.xxl),

                    KidsButton(
                      label: AppStrings.startLearning,
                      icon: Icons.play_arrow_rounded,
                      onTap: () => context.goNamed('modules'),
                      color: AppColors.btnPrimary,
                      shadowColor: AppColors.borderRed,
                      width: double.infinity,
                    ),

                    const SizedBox(height: AppSizes.md),

                    KidsButton(
                      label: AppStrings.myProgress,
                      icon: Icons.bar_chart_rounded,
                      onTap: () => context.goNamed('progress'),
                      color: AppColors.btnSecondary,
                      shadowColor: AppColors.borderBlue,
                      width: double.infinity,
                    ),

                    const SizedBox(height: AppSizes.md),

                    KidsButton(
                      label: AppStrings.settings,
                      icon: Icons.settings_rounded,
                      onTap: () => context.goNamed('settings'),
                      color: AppColors.btnSuccess,
                      shadowColor: AppColors.borderGreen,
                      width: double.infinity,
                    ),

                    const SizedBox(height: AppSizes.xxxl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
