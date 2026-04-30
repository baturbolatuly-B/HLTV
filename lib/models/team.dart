class Team {
  final String id;
  final String name;
  final String tag;
  final String logoUrl;
  final String region;
  final int ranking;
  final int earnings;
  final int wins;
  final int losses;
  final int mapsWon;
  final int mapsLost;
  final double winRate;
  final List<String> achievements;

  Team({
    required this.id,
    required this.name,
    required this.tag,
    required this.logoUrl,
    required this.region,
    required this.ranking,
    this.earnings = 0,
    this.wins = 0,
    this.losses = 0,
    this.mapsWon = 0,
    this.mapsLost = 0,
    this.winRate = 0,
    this.achievements = const [],
  });

  int get totalMatches => wins + losses;
}
