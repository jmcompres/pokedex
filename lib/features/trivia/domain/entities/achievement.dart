enum Achievement {
  firstGame(
    key: 'first_game',
    title: 'Primera partida',
    description: 'Completaste tu primera partida de trivia.',
    requirement: 'Completa 1 partida de trivia',
  ),
  perfectScore(
    key: 'perfect_score',
    title: 'Maestro Pokédex',
    description: 'Acertaste todas las preguntas de una partida.',
    requirement: 'Consigue 10/10 aciertos en una partida',
  ),
  fiveGames(
    key: 'five_games',
    title: 'Entrenador constante',
    description: 'Has completado 5 partidas de trivia.',
    requirement: 'Juega 5 partidas completas',
  ),
  streakFive(
    key: 'streak_five',
    title: 'Racha imparable',
    description: 'Encadenaste 5 aciertos consecutivos.',
    requirement: 'Acierta 5 preguntas seguidas en una partida',
  ),
  score1000(
    key: 'score_1000',
    title: 'Mil puntos',
    description: 'Superaste los 1 000 puntos acumulados.',
    requirement: 'Acumula 1 000 puntos en total',
  ),
  score5000(
    key: 'score_5000',
    title: 'Leyenda de la trivia',
    description: 'Superaste los 5 000 puntos acumulados.',
    requirement: 'Acumula 5 000 puntos en total',
  );

  const Achievement({
    required this.key,
    required this.title,
    required this.description,
    required this.requirement,
  });

  final String key;
  final String title;
  final String description;
  final String requirement;

  static Achievement? fromKey(String key) {
    for (final value in Achievement.values) {
      if (value.key == key) return value;
    }
    return null;
  }
}
