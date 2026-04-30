import '../models/team.dart';
import '../models/player.dart';
import '../models/match.dart';
import '../models/news.dart';
import '../models/user.dart';
import 'database_service.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final DatabaseService _db = DatabaseService();

  // ========== КОМАНДЫ ==========
  Future<List<Team>> getTeams({String? region}) async {
    final teams = await _db.getAllTeams();
    if (region != null && region != 'all') {
      return teams.where((t) => t.region == region).toList();
    }
    return teams;
  }

  Future<Team> getTeamById(String id) async {
    final team = await _db.getTeamById(id);
    if (team == null) throw Exception('Team not found');
    return team;
  }

  // ========== ИГРОКИ ==========
  Future<List<Player>> getTeamPlayers(String teamId) async {
    return await _db.getPlayersByTeam(teamId);
  }

  Future<Player> getPlayerById(String id) async {
    final player = await _db.getPlayerById(id);
    if (player == null) throw Exception('Player not found');
    return player;
  }

  Future<List<Player>> getAllPlayers() async {
    return await _db.getAllPlayers();
  }

  // ========== НОВОСТИ ==========
  Future<List<News>> getNews({int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return await _db.getAllNews(limit: limit);
  }

  Future<News> getNewsById(String id) async {
    final news = await _db.getNewsById(id);
    if (news == null) {
      throw Exception('News not found');
    }
    return news;
  }

  Future<void> createNews(Map<String, dynamic> newsData) async {
    await _db.createNews(newsData);
  }

  Future<void> toggleFavoriteTeam(String userId, String teamId) async {
    await _db.toggleFavoriteTeam(userId, teamId);
  }

  Future<void> toggleFavoritePlayer(String userId, String playerId) async {
    await _db.toggleFavoritePlayer(userId, playerId);
  }

  Future<bool> isTeamFavorite(String userId, String teamId) async {
    return await _db.isTeamFavorite(userId, teamId);
  }

  Future<bool> isPlayerFavorite(String userId, String playerId) async {
    return await _db.isPlayerFavorite(userId, playerId);
  }

  Future<void> updateAvatarUrl(String userId, String avatarUrl) async {
    await _db.updateAvatarUrl(userId, avatarUrl);
  }

  // ========== ЛАЙКИ ==========
  Future<void> likeNews(String newsId, String userId) async {
    await _db.likeNews(newsId, userId);
  }

  Future<void> unlikeNews(String newsId, String userId) async {
    await _db.unlikeNews(newsId, userId);
  }

  Future<bool> hasUserLikedNews(String newsId, String userId) async {
    return await _db.hasUserLikedNews(newsId, userId);
  }

  // ========== КОММЕНТАРИИ ==========
  Future<void> addComment(String targetId, String type, Comment comment) async {
    await _db.addComment(targetId, type, comment);
  }

  Future<void> likeComment(String commentId, String userId) async {
    await _db.likeComment(commentId, userId);
  }

  Future<List<Comment>> getComments(String targetId, String type) async {
    return await _db.getComments(targetId, type);
  }

  // ========== ПРОСМОТРЫ ==========
  Future<void> addNewsView(String newsId, {String? userId}) async {
    await _db.addNewsView(newsId, userId: userId);
  }

  Future<int> getNewsViewsCount(String newsId) async {
    return await _db.getNewsViewsCount(newsId);
  }

  // ========== МАТЧИ ==========
  Future<List<Match>> getMatches({String? status, String? teamId}) async {
    await Future.delayed(const Duration(seconds: 1));

    final teams = await getTeams();
    if (teams.isEmpty) return [];

    Team teamAt(int index) => teams[index % teams.length];

    final matches = [
      Match(
        id: 'live_1',
        tournamentName: 'BLAST Premier Fall Final',
        tournamentStage: 'Grand Final',
        homeTeam: TeamMatch(
          teamId: teamAt(0).id,
          teamName: teamAt(0).name,
          teamTag: teamAt(0).tag,
          logoUrl: teamAt(0).logoUrl,
          score: 2,
        ),
        awayTeam: TeamMatch(
          teamId: teamAt(1).id,
          teamName: teamAt(1).name,
          teamTag: teamAt(1).tag,
          logoUrl: teamAt(1).logoUrl,
          score: 1,
        ),
        date: DateTime.now(),
        status: 'live',
        format: 'bo3',
        streamUrl: 'https://twitch.tv/blastpremier',
      ),
      Match(
        id: 'upcoming_1',
        tournamentName: 'IEM Katowice 2024',
        tournamentStage: 'Quarterfinals',
        homeTeam: TeamMatch(
          teamId: teamAt(2).id,
          teamName: teamAt(2).name,
          teamTag: teamAt(2).tag,
          logoUrl: teamAt(2).logoUrl,
          score: 0,
        ),
        awayTeam: TeamMatch(
          teamId: teamAt(3).id,
          teamName: teamAt(3).name,
          teamTag: teamAt(3).tag,
          logoUrl: teamAt(3).logoUrl,
          score: 0,
        ),
        date: DateTime.now().add(const Duration(days: 2)),
        status: 'upcoming',
        format: 'bo3',
      ),
      Match(
        id: 'finished_1',
        tournamentName: 'ESL Pro League',
        tournamentStage: 'Semi-final',
        homeTeam: TeamMatch(
          teamId: teamAt(1).id,
          teamName: teamAt(1).name,
          teamTag: teamAt(1).tag,
          logoUrl: teamAt(1).logoUrl,
          score: 16,
        ),
        awayTeam: TeamMatch(
          teamId: teamAt(4).id,
          teamName: teamAt(4).name,
          teamTag: teamAt(4).tag,
          logoUrl: teamAt(4).logoUrl,
          score: 12,
        ),
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: 'finished',
        format: 'bo3',
      ),
    ];

    return matches.where((m) {
      final statusOk = status == null || m.status == status;
      final teamOk = teamId == null ||
          m.homeTeam.teamId == teamId ||
          m.awayTeam.teamId == teamId;
      return statusOk && teamOk;
    }).toList();
  }

  Future<Match> getMatchById(String id) async {
    final matches = await getMatches();
    return matches.firstWhere((m) => m.id == id);
  }
}
