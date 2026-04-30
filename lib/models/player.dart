class Player {
  final String id;
  final String nickname;
  final String name;
  final String surname;
  final String photoUrl;
  final String country;
  final String teamId;
  final String teamName;
  final String teamTag;
  final int age;
  final String role;
  final double rating;
  final int kills;
  final int deaths;
  final int assists; // ДОБАВЛЯЕМ ЭТО ПОЛЕ
  final double kdRatio;
  final double adr;
  final double impact;
  final int headshots;
  final double headshotPercentage;
  final int mapsPlayed;
  final List<String> achievements;

  Player({
    required this.id,
    required this.nickname,
    required this.name,
    required this.surname,
    required this.photoUrl,
    required this.country,
    required this.teamId,
    required this.teamName,
    required this.teamTag,
    required this.age,
    required this.role,
    this.rating = 0,
    this.kills = 0,
    this.deaths = 0,
    this.assists = 0, // ДОБАВЛЯЕМ В КОНСТРУКТОР
    this.kdRatio = 0,
    this.adr = 0,
    this.impact = 0,
    this.headshots = 0,
    this.headshotPercentage = 0,
    this.mapsPlayed = 0,
    this.achievements = const [],
  });

  String get fullName => '$name $surname';
}
