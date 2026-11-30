abstract final class SyncResourceKeys {
  static const reference = 'reference';
  static const catalog = 'catalog';
  static const verification = 'catalog_verification'; //solo para la periódica

  static String detail(int pokemonId) => 'detail:$pokemonId';
}
