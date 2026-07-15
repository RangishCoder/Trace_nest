import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/kids_button.dart';
import '../../widgets/kids_widgets.dart';
import '../../../services/audio_service.dart';

class IntroductionScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const IntroductionScreen({super.key, required this.lessonId});

  @override
  ConsumerState<IntroductionScreen> createState() => _IntroductionScreenState();
}

class _IntroductionScreenState extends ConsumerState<IntroductionScreen>
    with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playAudio());
  }

  Future<void> _playAudio() async {
    final letter = ref.read(letterProvider(widget.lessonId));
    if (letter != null) {
      await AudioService.playLetter(letter.audioAsset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final letter = ref.watch(letterProvider(widget.lessonId));

    if (letter == null) {
      return const Scaffold(body: Center(child: Text('Letter not found')));
    }

    return Scaffold(
      backgroundColor: AppColors.bgIntro,
      body: KidsBackground(
        bgColor: AppColors.bgIntro,
        shapeColor: AppColors.accentCoral,
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            final moduleId = letter.moduleIndex == 0 ? 'uyir' : 'mei';
                            context.goNamed(
                              'lessons',
                              pathParameters: {'moduleId': moduleId},
                            );
                          },
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        ),
                        const Expanded(
                          child: Text(
                            AppStrings.stage1Title,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: AppSizes.fontLg,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ).animate().fadeIn(duration: 400.ms),

                    const SizedBox(height: AppSizes.lg),

                    KidsCard(
                      borderColor: AppColors.accentCoral,
                      bgColor: AppColors.cardWhite,
                      padding: const EdgeInsets.all(AppSizes.xl),
                      child: SizedBox(
                        height: AppSizes.letterHero,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Text(
                            letter.tamil,
                            style: const TextStyle(
                              fontFamily: 'HindMadurai',
                              fontSize: AppSizes.letterHero,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0, 0),
                          end: const Offset(1, 1),
                          duration: 600.ms,
                          curve: Curves.elasticOut,
                        ),

                    const SizedBox(height: AppSizes.xl),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '"${letter.romanized}"',
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: AppSizes.fontXl,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentCoral,
                          ),
                        ),
                        const SizedBox(width: AppSizes.md),
                        KidsIconButton(
                          icon: Icons.volume_up_rounded,
                          onTap: _playAudio,
                          color: AppColors.btnSecondary,
                          shadowColor: AppColors.borderBlue,
                        ),
                      ],
                    ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

                    const SizedBox(height: AppSizes.sm),

                    const Text(
                      AppStrings.tapToHear,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: AppSizes.fontSm,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ).animate().fadeIn(delay: 600.ms),

                    const SizedBox(height: AppSizes.xl),

                    KidsButton(
                      label: AppStrings.startTracing,
                      icon: Icons.draw_rounded,
                      onTap: () => context.goNamed(
                        'trace',
                        pathParameters: {'lessonId': letter.id},
                      ),
                      color: AppColors.btnPrimary,
                      shadowColor: AppColors.borderRed,
                      width: double.infinity,
                    ).animate().slideY(
                          begin: 0.4,
                          end: 0,
                          delay: 700.ms,
                          duration: 400.ms,
                          curve: Curves.easeOut,
                        ),

                    const SizedBox(height: AppSizes.xl),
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
