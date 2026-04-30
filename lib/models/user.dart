class User {
  final String id;
  final String username;
  final String email;
  final String avatarUrl;
  final int level;
  final int xp;
  final int postsCount;
  final int commentsCount;
  final DateTime joinedAt;
  final List<String> favoriteTeams;
  final List<String> favoritePlayers;
  final Map<String, int> badges;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.avatarUrl,
    this.level = 1,
    this.xp = 0,
    this.postsCount = 0,
    this.commentsCount = 0,
    required this.joinedAt,
    this.favoriteTeams = const [],
    this.favoritePlayers = const [],
    this.badges = const {},
    this.role = 'user',
  });

  bool get isEditor =>
      role == 'editor' || role == 'moderator' || role == 'admin';
  bool get isModerator => role == 'moderator' || role == 'admin';
  bool get isAdmin => role == 'admin';

  String get levelTitle {
    if (level <= 5) return 'Rookie';
    if (level <= 10) return 'Amateur';
    if (level <= 20) return 'Semi-Pro';
    if (level <= 35) return 'Pro';
    return 'Global Elite';
  }

  double get xpProgress {
    return xp / (level * 100);
  }
}

class Comment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final DateTime createdAt;
  final int likes;
  final List<Comment> replies;
  bool isPinned;
  bool isEdited;

  Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.content,
    required this.createdAt,
    this.likes = 0,
    this.replies = const [],
    this.isPinned = false,
    this.isEdited = false,
  });
}
