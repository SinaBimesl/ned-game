import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/category_style.dart';
import '../../data/models/vocabulary_word.dart';
import '../../data/words/vocabulary_bank.dart';
import '../../data/words/word_meanings.dart';
import '../../shared/widgets/word_image.dart';
import '../../shared/widgets/pronunciation_button.dart';
import '../settings/settings_controller.dart';
import 'learning_controller.dart';

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});
  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  WordCategory? _category;
  int _index = 0;
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(ageLevelProvider);
    final known = ref.watch(learningControllerProvider);
    final words = wordsAtLevel(level)
        .where((w) => _category == null || w.category == _category)
        .toList();
    if (words.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No words in this topic.')),
      );
    }
    final word = words[_index % words.length];
    final learnedCount = words.where((w) => known.contains(w.word)).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Word studio')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'A little practice. A big step.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                '$learnedCount / ${words.length} learned · ${LevelStyle.label(level)}',
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: learnedCount / words.length,
                borderRadius: BorderRadius.circular(8),
                minHeight: 8,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _category == null,
                    onSelected: (_) => _filter(null),
                  ),
                  for (final category in WordCategory.values)
                    ChoiceChip(
                      label: Text(CategoryStyle.label(category)),
                      selected: _category == category,
                      onSelected: (_) => _filter(category),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${_index % words.length + 1} / ${words.length}',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 16),
                      WordImage(word: word, size: 190, showWord: false),
                      const SizedBox(height: 16),
                      Text(
                        _revealed ? word.word : 'What is this?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      if (_revealed)
                        Text(
                          wordMeanings[word.word] ?? '',
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontSize: 24),
                        ),
                      const SizedBox(height: 12),
                      PronunciationButton(word: word),
                      TextButton.icon(
                        onPressed: () => setState(() => _revealed = !_revealed),
                        icon: Icon(
                          _revealed
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        label: Text(
                          _revealed
                              ? 'Hide answer'
                              : 'Reveal word · نمایش معنی',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  await ref
                      .read(learningControllerProvider.notifier)
                      .toggle(word.word);
                },
                icon: Icon(
                  known.contains(word.word)
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                ),
                label: Text(
                  known.contains(word.word)
                      ? 'Learned · tap to review again'
                      : 'I know this word',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _index == 0 ? null : () => _move(-1),
                      child: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _move(1),
                      child: const Text('Next word'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Look, say it aloud, then reveal the answer. Revisit the words you are still learning.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _filter(WordCategory? category) => setState(() {
    _category = category;
    _index = 0;
    _revealed = false;
  });
  void _move(int direction) => setState(() {
    _index += direction;
    _revealed = false;
  });
}
