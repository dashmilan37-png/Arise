enum Rank {
  e('Beginner'),
  d('Awakened'),
  c('Athlete'),
  b('Elite'),
  a('Commander'),
  s('Legend'),
  ss('Monarch');

  const Rank(this.title);
  final String title;
  String get code => name.toUpperCase();
}
