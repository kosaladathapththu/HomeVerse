import 'dart:math';
import 'game.dart';

class ArcadeQuestion {
  final String art, prompt, answer, explanation;
  final List<String> options;
  const ArcadeQuestion(this.art, this.prompt, this.answer, this.options,
      this.explanation);
}

enum ArcadeGame {
  roomSorter('Room sorter', 'Find a home for each item', 'dresser', [
    ArcadeQuestion('bed', 'Where would you normally place a bed?',
      'Bedroom', ['Bedroom', 'Garden', 'Bathroom'], 'A bed belongs in a sleeping space.'),
    ArcadeQuestion('fridge', 'Which room is best for keeping food chilled?',
      'Kitchen', ['Study', 'Kitchen', 'Bedroom'], 'The kitchen is a useful place for a fridge.'),
    ArcadeQuestion('bench', 'Where is an outdoor garden bench designed to go?',
      'Garden', ['Bathroom', 'Kitchen', 'Garden'], 'Garden benches offer outdoor seating.'),
    ArcadeQuestion('desk', 'Which room is designed for working at a desk?',
      'Study', ['Study', 'Bathroom', 'Utility room'], 'A study is a space for reading and working.'),
    ArcadeQuestion('washer', 'Which room is designed for laundry?',
      'Utility room', ['Garden', 'Utility room', 'Bedroom'], 'A utility room is often used for laundry.'),
    ArcadeQuestion('vanity', 'Where would you usually find a sink vanity?',
      'Bathroom', ['Bedroom', 'Study', 'Bathroom'], 'A bathroom vanity holds a basin.'),
  ]),
  homeChoices('Home choices', 'Practice helpful household decisions', 'floorlamp', [
    ArcadeQuestion('lamp', 'You no longer need a room light. What is a helpful choice?',
      'Switch it off if safe', ['Leave it on always', 'Switch it off if safe', 'Ignore it'],
      'Turning off an unnecessary light can save energy.'),
    ArcadeQuestion('plant', 'Before watering a houseplant, what could you check?',
      'Whether it needs water', ['Whether it needs water', 'Only the clock', 'Nothing'],
      'Different plants need different amounts of water.'),
    ArcadeQuestion('hamper', 'What could help organize dirty clothes?',
      'Use a laundry basket', ['Put them on the desk', 'Use a laundry basket', 'Hide them outside'],
      'A laundry basket can keep clothes together until washing.'),
    ArcadeQuestion('fridge', 'After taking food out of a fridge, what should you do?',
      'Close the door properly', ['Keep the door open', 'Unplug it', 'Close the door properly'],
      'Closing the door helps the fridge keep its temperature.'),
    ArcadeQuestion('reading', 'An appliance looks damaged. What is a safer choice?',
      'Stop using it and seek help', ['Keep using it', 'Stop using it and seek help', 'Ignore the damage'],
      'Avoid using damaged electrical equipment until it has been checked.'),
    ArcadeQuestion('chair', 'You did not do a planned household task. How should you record it?',
      'Leave it unconfirmed', ['Mark it completed anyway', 'Leave it unconfirmed', 'Claim the reward first'],
      'Record what actually happened, rather than pretending a task is done.'),
  ]);

  final String title, description, furnitureId;
  final List<ArcadeQuestion> questions;
  const ArcadeGame(this.title, this.description, this.furnitureId, this.questions);
  String get prizeKey => 'arcade-prize:$name';
  bool earned(GameState g) => g.habits.bonuses.contains(prizeKey);
}

class ArcadeRound {
  final ArcadeGame game;
  final List<ArcadeQuestion> questions;
  final Map<int, String> _answers = {};
  int _index = 0;

  ArcadeRound(this.game, {Random? random})
      : questions = List.unmodifiable(
            game.questions.toList()..shuffle(random ?? Random()));
  int get index => _index;
  bool get finished => _index == questions.length;
  ArcadeQuestion? get current => finished ? null : questions[_index];
  String? get selected => _answers[_index];
  int get score => _answers.entries
      .where((e) => questions[e.key].answer == e.value).length;
  bool get won => finished && score == questions.length;

  bool answer(String value) {
    final q = current;
    if (q == null || selected != null || !q.options.contains(value)) return false;
    _answers[_index] = value;
    return true;
  }

  bool advance() {
    if (finished || selected == null) return false;
    _index++;
    return true;
  }
}

/// These are virtual practice games, never actual responsibility confirmations.
/// Uses the existing saved bonus ledger for one-time prize ownership.
bool collectArcadePrize(GameState state, ArcadeRound round) {
  if (!round.won || round.game.earned(state)) return false;
  if (!state.habits.bonuses.add(round.game.prizeKey)) return false;
  state.awardFurniture(round.game.furnitureId);
  state.addAlert('Arcade prize', '${round.game.title} · ${itemById(round.game.furnitureId).name}',
      unique: round.game.prizeKey);
  return true;
}
