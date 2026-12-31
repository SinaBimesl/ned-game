import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/category_style.dart';
import '../../data/words/vocabulary_bank.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/stat_chip.dart';
import '../../shared/widgets/word_image.dart';
import '../learn/learning_controller.dart';
import '../settings/settings_controller.dart';
import 'progress_controller.dart';
import '../../core/audio/audio_service.dart';
import '../../shared/widgets/reveal_motion.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressControllerProvider);
    final level = ref.watch(ageLevelProvider);
    final known = ref.watch(learningControllerProvider);
    final words = wordsAtLevel(level);
    final learned = words.where((w) => known.contains(w.word)).length;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: AppStrings.settings,
            onPressed: () => context.pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Image.asset(
                        'assets/images/brand/logo.png',
                        width: 82,
                        height: 82,
                        cacheWidth: 200,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Small steps,\nbig discoveries.',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppConstants.tagline,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F299A),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR NEXT ADVENTURE',
                        style: TextStyle(
                          color: Color(0xFFFFCF64),
                          fontSize: 11,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'A few words.\nA world of possibility.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Discover a picture, hear the word,\nand bring its letters together.',
                        style: TextStyle(color: Color(0xFFF9E5FF), height: 1.6),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: AppStrings.play,
                        icon: Icons.play_arrow_rounded,
                        color: const Color(0xFFD95674),
                        onPressed: () {
                          ref.read(audioServiceProvider).startMusic();
                          context.pushNamed(AppRoutes.category);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatChip(
                      icon: Icons.flag_rounded,
                      value: '${AppStrings.level} ${progress.level}',
                    ),
                    StatChip(
                      icon: Icons.emoji_events_rounded,
                      value: '${AppStrings.highScore} ${progress.highScore}',
                      color: const Color(0xFFDAA537),
                    ),
                    StatChip(
                      icon: LevelStyle.icon(level),
                      value: LevelStyle.label(level),
                      color: LevelStyle.color(level),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SizedBox(height: 18),
                RevealMotion(
                  child: Card(
                    color: const Color(0xFFFFD978),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: const Icon(
                        Icons.rocket_launch_rounded,
                        size: 40,
                        color: Color(0xFF8B35B5),
                      ),
                      title: const Text(
                        'Challenge arcade',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      subtitle: const Text(
                        '3 new games · 20 welcome points · streak rewards',
                      ),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => context.push('/arcade'),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Make it stick',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      '$learned / ${words.length}',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: words.isEmpty ? 0 : learned / words.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => context.pushNamed(AppRoutes.learn),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          if (words.isNotEmpty)
                            WordImage(
                              word: words.first,
                              size: 72,
                              showWord: false,
                            ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Word studio',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Pictures, pronunciation\n& Persian meanings',
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded, color: primary),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.spa_outlined, size: 16),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Learn at your pace. Your progress stays on this device.',
                        style: TextStyle(fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
