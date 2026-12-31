import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_controller.dart';

class LearningController extends Notifier<Set<String>> {
  static const storageKey = 'learning.known_words';
  @override
  Set<String> build() => Set.unmodifiable(
    ref.read(sharedPreferencesProvider).getStringList(storageKey) ?? [],
  );

  Future<void> toggle(String word) async {
    final next = {...state};
    if (!next.add(word)) next.remove(word);
    state = Set.unmodifiable(next);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(storageKey, next.toList()..sort());
  }

  Future<void> reset() async {
    state = const {};
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}

final learningControllerProvider =
    NotifierProvider<LearningController, Set<String>>(LearningController.new);
