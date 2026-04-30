class Match {
  final String id;
  final String tournamentName;
  final String tournamentStage;
  final TeamMatch homeTeam;
  final TeamMatch awayTeam;
  final DateTime date;
  final String status;
  final String format;
  final List<MapScore>? maps;
  final String? streamUrl;
  final Map<String, dynamic>? liveStats;

  Match({
    required this.id,
    required this.tournamentName,
    required this.tournamentStage,
    required this.homeTeam,
    required this.awayTeam,
    required this.date,
    required this.status,
    required this.format,
    this.maps,
    this.streamUrl,
    this.liveStats,
  });

  bool get isLive => status == 'live';
  bool get isFinished => status == 'finished';

  String get formattedDate {
    final now = DateTime.now();
    final diff = date.difference(now).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return '${date.day}.${date.month}.${date.year}';
  }

  String get time =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class TeamMatch {
  final String teamId;
  final String teamName;
  final String teamTag;
  final String logoUrl;
  final int score;
  final List<String>? pickedMaps;
  final List<String>? bannedMaps;

  TeamMatch({
    required this.teamId,
    required this.teamName,
    required this.teamTag,
    required this.logoUrl,
    this.score = 0,
    this.pickedMaps,
    this.bannedMaps,
  });
}

class MapScore {
  final String mapName;
  final int homeTeamScore;
  final int awayTeamScore;
  final bool isFinished;
  final String? winner;

  MapScore({
    required this.mapName,
    required this.homeTeamScore,
    required this.awayTeamScore,
    this.isFinished = false,
    this.winner,
  });
}
