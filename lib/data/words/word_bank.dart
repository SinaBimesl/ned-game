import '../models/word.dart';

/// Static word list bundled with the app. Swap this out for a JSON asset or a
/// remote source later; [WordRepository] is the only consumer.
const List<Word> kWordBank = <Word>[
  // easy
  Word(text: 'apple', hint: 'A fruit that keeps the doctor away', difficulty: Difficulty.easy),
  Word(text: 'river', hint: 'Water flowing to the sea', difficulty: Difficulty.easy),
  Word(text: 'cloud', hint: 'It floats and can bring rain', difficulty: Difficulty.easy),
  Word(text: 'stone', hint: 'Hard and found on the ground', difficulty: Difficulty.easy),
  Word(text: 'tiger', hint: 'A big striped cat', difficulty: Difficulty.easy),
  Word(text: 'bread', hint: 'Baked from flour and water', difficulty: Difficulty.easy),
  Word(text: 'green', hint: 'The colour of grass', difficulty: Difficulty.easy),
  Word(text: 'house', hint: 'A place where people live', difficulty: Difficulty.easy),

  // medium
  Word(text: 'planet', hint: 'Earth is one of them', difficulty: Difficulty.medium),
  Word(text: 'silver', hint: 'A shiny precious metal', difficulty: Difficulty.medium),
  Word(text: 'garden', hint: 'Where flowers are grown', difficulty: Difficulty.medium),
  Word(text: 'candle', hint: 'It burns with a wick', difficulty: Difficulty.medium),
  Word(text: 'bridge', hint: 'It crosses a river', difficulty: Difficulty.medium),
  Word(text: 'forest', hint: 'Many trees together', difficulty: Difficulty.medium),
  Word(text: 'market', hint: 'Where goods are bought and sold', difficulty: Difficulty.medium),
  Word(text: 'winter', hint: 'The coldest season', difficulty: Difficulty.medium),

  // hard
  Word(text: 'harmony', hint: 'Pleasing agreement of sounds', difficulty: Difficulty.hard),
  Word(text: 'journey', hint: 'Travel from one place to another', difficulty: Difficulty.hard),
  Word(text: 'gravity', hint: 'It keeps your feet on the ground', difficulty: Difficulty.hard),
  Word(text: 'mystery', hint: 'Something not yet explained', difficulty: Difficulty.hard),
  Word(text: 'compass', hint: 'It points to the north', difficulty: Difficulty.hard),
  Word(text: 'diamond', hint: 'The hardest gemstone', difficulty: Difficulty.hard),
  Word(text: 'lantern', hint: 'A portable light in a case', difficulty: Difficulty.hard),
  Word(text: 'whisper', hint: 'To speak very softly', difficulty: Difficulty.hard),
];
