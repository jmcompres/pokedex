abstract final class TriviaRules {
  static const int questionsPerGame = 10;
  static const int optionsPerQuestion = 4;
  static const int secondsPerQuestion = 15;
  static const int minEligiblePokemon = 20;
  static const int basePoints = 100;
  static const int bonusPerSecond = 10;
  static int calculatePoints({
    required bool correct,
    required int remainingSeconds,
  }) {
    if (!correct) return 0;
    final clamped = remainingSeconds.clamp(0, secondsPerQuestion);
    return basePoints + (clamped * bonusPerSecond);
  }
}
