import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/category_style.dart';
import '../../data/models/vocabulary_word.dart';
import '../../data/words/word_meanings.dart';
import '../../shared/widgets/word_image.dart';
import '../../shared/widgets/pronunciation_button.dart';
import '../../shared/widgets/reveal_motion.dart';
import '../home/progress_controller.dart';
import '../settings/settings_controller.dart';
import 'arcade_controller.dart';

class ArcadeScreen extends ConsumerStatefulWidget {
  const ArcadeScreen({super.key});
  @override
  ConsumerState<ArcadeScreen> createState() => _ArcadeScreenState();
}

class _ArcadeScreenState extends ConsumerState<ArcadeScreen> {
  Challenge _mode = Challenge.picture;
  WordCategory _category = WordCategory.animals;
  bool _playing = false;
  static const names = ['Picture quest', 'Sound detective', 'Meaning match'];
  static const icons = [
    Icons.photo_library_rounded,
    Icons.headphones_rounded,
    Icons.translate_rounded,
  ];
  static const colors = [
    Color(0xFF7746D9),
    Color(0xFF087EB6),
    Color(0xFFC94383),
  ];
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(arcadeProvider);
    final controller = ref.read(arcadeProvider.notifier);
    final level = ref.watch(progressControllerProvider).level;
    final age = ref.watch(ageLevelProvider);
    final tier = level >= 8
        ? 'Champion'
        : level >= 4
        ? 'Builder'
        : 'Explorer';
    final color = colors[_mode.index];
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return Scaffold(
      appBar: AppBar(
        title: Text(_playing ? names[_mode.index] : 'Challenge arcade'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (!_playing) ...[
                RevealMotion(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF7544D6),
                          Color(0xFFDB438D),
                          Color(0xFFF49A38),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Three new ways\nto discover English.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          '20 welcome points · 3 hearts\nEvery third correct answer earns +5!',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${LevelStyle.label(age)} · $tier · Level $level',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final mode in Challenge.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: colors[mode.index].withValues(alpha: .13),
                      child: ListTile(
                        selected: _mode == mode,
                        onTap: () => setState(() => _mode = mode),
                        title: Text(names[mode.index]),
                        leading: Icon(
                          icons[mode.index],
                          color: colors[mode.index],
                        ),
                        subtitle: Text(
                          [
                            'See the picture. Choose the word.',
                            'Listen first. Choose what you hear.',
                            'Read the Persian meaning. Find the English word.',
                          ][mode.index],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in WordCategory.values)
                      ChoiceChip(
                        label: Text(CategoryStyle.label(category)),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    controller.start(_mode, _category);
                    setState(() => _playing = true);
                  },
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: const Text('Start challenge'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Difficulty grows at levels 4 and 8. Vocabulary always stays in your selected age group. No timers. Take your time.',
                  textAlign: TextAlign.center,
                ),
              ] else if (state.finished) ...[
                RevealMotion(
                  child: Column(
                    children: [
                      Icon(
                        state.lives > 0
                            ? Icons.emoji_events_rounded
                            : Icons.favorite_rounded,
                        color: state.lives > 0 ? Colors.amber : Colors.pink,
                        size: 88,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        state.lives > 0 ? 'Quest complete!' : 'Keep exploring!',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${state.score} points',
                        style: TextStyle(
                          fontSize: 32,
                          color: color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.lives > 0 ? 'You earned the next level.' : 'Your best score is saved. Try these words again.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => setState(() => _playing = false),
                  child: const Text('Choose another challenge'),
                ),
              ] else ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      '${state.index + 1} / ${state.words.length}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 20, end: state.score),
                      duration: motion,
                      builder: (c, v, _) => Text(
                        '$v points',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: color,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        state.lives,
                        (_) => const Icon(
                          Icons.favorite_rounded,
                          color: Color(0xFFE14573),
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: 0,
                    end:
                        (state.index + (state.solved ? 1 : 0)) /
                        state.words.length,
                  ),
                  duration: motion,
                  builder: (c, v, _) => LinearProgressIndicator(
                    value: v,
                    color: color,
                    minHeight: 9,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  child: Card(
                    key: ValueKey('${state.current.word}-${state.solved}'),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          if (_mode == Challenge.picture)
                            WordImage(
                              word: state.current,
                              size: 170,
                              showWord: state.solved,
                            ),
                          if (_mode == Challenge.listening)
                            Icon(
                              Icons.headphones_rounded,
                              size: 100,
                              color: color,
                            ),
                          if (_mode == Challenge.meaning)
                            Text(
                              wordMeanings[state.current.word]!,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          const SizedBox(height: 12),
                          if (_mode != Challenge.meaning || state.solved)
                            PronunciationButton(word: state.current),
                          Text(
                            state.solved
                                ? (state.streak % 3 == 0
                                      ? 'Streak bonus! +15'
                                      : 'Brilliant! +10')
                                : _mode == Challenge.listening
                                ? 'Tap Listen, then choose the word.'
                                : 'Choose the matching English word.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (state.solved)
                            Text(
                              '${state.current.word} · ${wordMeanings[state.current.word]}',
                              style: const TextStyle(fontSize: 20),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final word in state.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedContainer(
                      duration: motion,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: state.solved && word.word == state.current.word
                            ? const Color(0xFFD8F5C2)
                            : state.wrong.contains(word.word)
                            ? const Color(0xFFFFDEE8)
                            : color.withValues(alpha: .09),
                      ),
                      child: OutlinedButton(
                        onPressed:
                            state.solved || state.wrong.contains(word.word)
                            ? null
                            : () => controller.answer(word.word),
                        child: Text(
                          word.word,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.wrong.isNotEmpty && !state.solved)
                  const Text(
                    'Almost! Listen or look again.',
                    textAlign: TextAlign.center,
                  ),
                if (state.solved)
                  FilledButton.icon(
                    onPressed: controller.next,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      state.index + 1 == state.words.length
                          ? 'Finish quest'
                          : 'Next question',
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
