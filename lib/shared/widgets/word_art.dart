import 'package:material_ui/material_ui.dart';

import '../../data/models/vocabulary_word.dart';

/// Shared illustration sheets avoid one decoded image for each word.
class WordArt extends StatelessWidget {
  const WordArt({super.key, required this.word, required this.size});
  final VocabularyWord word;
  final double size;
  // The generated food sheet has uneven row heights. Crop its actual cells
  // so adjacent illustrations and grid lines never enter the clue.
  static const _foodRows = [0.0, 233.0, 455.0, 663.0, 859.0, 1055.0, 1254.0];
  static const sheets = <WordCategory, List<String>>{
    WordCategory.animals: [
      'cat',
      'dog',
      'cow',
      'pig',
      'duck',
      'fish',
      'bird',
      'bee',
      'giraffe',
      'dolphin',
      'penguin',
      'squirrel',
      'tortoise',
      'ostrich',
      'leopard',
      'hedgehog',
      'chameleon',
      'orangutan',
      'porcupine',
      'armadillo',
      'platypus',
      'wildebeest',
      'albatross',
      'mongoose',
    ],
    WordCategory.objects: [
      'ball',
      'book',
      'cup',
      'chair',
      'table',
      'door',
      'spoon',
      'shoe',
      'clock',
      'key',
      'backpack',
      'umbrella',
      'scissors',
      'keyboard',
      'blanket',
      'ladder',
      'mirror',
      'bottle',
      'telescope',
      'thermostat',
      'stapler',
      'chandelier',
    ],
    WordCategory.verbs: [
      'run',
      'jump',
      'eat',
      'sleep',
      'walk',
      'sing',
      'read',
      'play',
      'drink',
      'write',
      'climb',
      'dance',
      'listen',
      'shout',
      'carry',
      'build',
      'paint',
      'swim',
      'negotiate',
      'investigate',
      'whisper',
      'celebrate',
    ],
    WordCategory.food: [
      'apple',
      'banana',
      'bread',
      'milk',
      'egg',
      'rice',
      'cake',
      'pear',
      'carrot',
      'tomato',
      'potato',
      'cheese',
      'cookie',
      'butter',
      'cherry',
      'grapes',
      'avocado',
      'broccoli',
      'mushroom',
      'pineapple',
      'blueberry',
      'cucumber',
      'pomegranate',
      'cauliflower',
    ],
    WordCategory.travel: [
      'car',
      'bus',
      'boat',
      'bike',
      'taxi',
      'train',
      'plane',
      'ship',
      'airport',
      'station',
      'ticket',
      'suitcase',
      'helmet',
      'bridge',
      'tunnel',
      'street',
      'ambulance',
      'helicopter',
      'motorcycle',
      'passport',
      'escalator',
      'roundabout',
      'intersection',
      'lighthouse',
    ],
  };
  static const numbers = <String, String>{
    'one': '1',
    'two': '2',
    'three': '3',
    'four': '4',
    'five': '5',
    'six': '6',
    'seven': '7',
    'eight': '8',
    'nine': '9',
    'ten': '10',
    'eleven': '11',
    'twelve': '12',
    'thirteen': '13',
    'fifteen': '15',
    'twenty': '20',
    'thirty': '30',
    'fifty': '50',
    'hundred': '100',
    'thousand': '1,000',
    'million': '1M',
    'billion': '1B',
    'dozen': '12',
    'quarter': '1/4',
    'half': '1/2',
  };
  static const colors = <String, Color>{
    'red': Color(0xFFE64D46),
    'blue': Color(0xFF367DDA),
    'green': Color(0xFF299B59),
    'yellow': Color(0xFFF6D546),
    'black': Color(0xFF20242A),
    'white': Color(0xFFFFFFFF),
    'pink': Color(0xFFF294BA),
    'brown': Color(0xFF87563B),
    'orange': Color(0xFFF3963B),
    'purple': Color(0xFF894DB4),
    'gray': Color(0xFF92949A),
    'gold': Color(0xFFD5AB39),
    'silver': Color(0xFFC5CBD2),
    'violet': Color(0xFF9A6BCE),
    'maroon': Color(0xFF7C283F),
    'beige': Color(0xFFDFCCAB),
    'turquoise': Color(0xFF34BDB8),
    'crimson': Color(0xFFAE203E),
    'lavender': Color(0xFFC4ACE2),
    'charcoal': Color(0xFF3F454C),
    'indigo': Color(0xFF44358A),
    'magenta': Color(0xFFC62C95),
  };
  @override
  Widget build(BuildContext context) {
    final entries = sheets[word.category];
    final index = entries?.indexOf(word.word) ?? -1;
    if (index >= 0) {
      final food = word.category == WordCategory.food;
      final row = index ~/ 4;
      final sourceWidth = food ? 1254.0 : 4.0;
      final sourceHeight = food ? 1254.0 : 6.0;
      final inset = food ? 3.0 : 0.0;
      final cellWidth = sourceWidth / 4 - 2 * inset;
      final cellHeight = food
          ? _foodRows[row + 1] - _foodRows[row] - 2 * inset
          : 1.0;
      final left = (index % 4) * sourceWidth / 4 + inset;
      final top = food ? _foodRows[row] + inset : row.toDouble();
      final width = size * sourceWidth / cellWidth;
      final height = size * sourceHeight / cellHeight;
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment(
            -1 + 2 * left / (sourceWidth - cellWidth),
            -1 + 2 * top / (sourceHeight - cellHeight),
          ),
          minWidth: width,
          maxWidth: width,
          minHeight: height,
          maxHeight: height,
          child: Image.asset(
            'assets/images/atlases/${word.category.name}.png',
            width: width,
            height: height,
            fit: BoxFit.fill,
            cacheWidth: 768,
          ),
        ),
      );
    }
    if (word.category == WordCategory.colors && colors.containsKey(word.word)) {
      return ColoredBox(
        color: const Color(0xFFFFF6E2),
        child: Center(
          child: Container(
            width: size * .72,
            height: size * .72,
            decoration: BoxDecoration(
              color: colors[word.word],
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x22000000), width: 2),
            ),
          ),
        ),
      );
    }
    return ColoredBox(
      color: const Color(0xFFFFF6E2),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(size * .12),
          child: FittedBox(
            child: Text(
              numbers[word.word] ?? '?',
              style: TextStyle(
                fontSize: size * .42,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF167D70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
