import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import '../models/user.dart';
import '../models/team.dart';
import '../models/player.dart';
import '../models/news.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final appDocDir = await getApplicationDocumentsDirectory();
      path = join(appDocDir.path, 'csportal.db');
    } else {
      path = join(await getDatabasesPath(), 'csportal.db');
    }

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
    );
  }

  String _asString(dynamic value) => value?.toString() ?? '';

  int _asInt(dynamic value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  double _asDouble(dynamic value, [double fallback = 0]) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  Map<String, int> _decodeIntMap(dynamic value) {
    if (value == null) return {};
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _asInt(v)));
    }
    if (value is String && value.isNotEmpty) {
      final decoded = jsonDecode(value) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k.toString(), _asInt(v)));
    }
    return {};
  }

  List<String> _decodeStringList(dynamic value) {
    if (value == null) return [];
    if (value is String && value.isNotEmpty) {
      return List<String>.from(jsonDecode(value));
    }
    if (value is List) return List<String>.from(value);
    return [];
  }

  News _newsFromMap(
    Map<String, dynamic> map, {
    int likes = 0,
    int views = 0,
    int comments = 0,
  }) {
    return News(
      id: _asString(map['id']),
      title: _asString(map['title']),
      content: _asString(map['content']),
      imageUrl: _asString(map['image_url']),
      publishedAt:
          DateTime.tryParse(_asString(map['published_at'])) ?? DateTime.now(),
      author: _asString(map['author']),
      category: _asString(map['category']),
      views: views,
      likes: likes,
      comments: comments,
      relatedTeams: _decodeStringList(map['related_teams']),
      relatedPlayers: _decodeStringList(map['related_players']),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Таблица пользователей
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        email TEXT NOT NULL,
        avatar_url TEXT,
        role TEXT DEFAULT 'user',
        level INTEGER DEFAULT 1,
        xp INTEGER DEFAULT 0,
        posts_count INTEGER DEFAULT 0,
        comments_count INTEGER DEFAULT 0,
        joined_at TEXT NOT NULL,
        favorite_teams TEXT,
        favorite_players TEXT,
        badges TEXT
      )
    ''');

    // Таблица команд
    await db.execute('''
      CREATE TABLE teams(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        tag TEXT NOT NULL,
        logo_url TEXT,
        region TEXT,
        ranking INTEGER,
        earnings INTEGER,
        wins INTEGER DEFAULT 0,
        losses INTEGER DEFAULT 0,
        maps_won INTEGER DEFAULT 0,
        maps_lost INTEGER DEFAULT 0,
        win_rate REAL DEFAULT 0,
        achievements TEXT
      )
    ''');

    // Таблица игроков
    await db.execute('''
      CREATE TABLE players(
        id TEXT PRIMARY KEY,
        nickname TEXT NOT NULL,
        name TEXT NOT NULL,
        surname TEXT NOT NULL,
        photo_url TEXT,
        country TEXT,
        team_id TEXT,
        team_name TEXT,
        team_tag TEXT,
        age INTEGER,
        role TEXT,
        rating REAL DEFAULT 0,
        kills INTEGER DEFAULT 0,
        deaths INTEGER DEFAULT 0,
        assists INTEGER DEFAULT 0,
        kd_ratio REAL DEFAULT 0,
        adr REAL DEFAULT 0,
        impact REAL DEFAULT 0,
        headshots INTEGER DEFAULT 0,
        headshot_percentage REAL DEFAULT 0,
        maps_played INTEGER DEFAULT 0,
        achievements TEXT,
        FOREIGN KEY (team_id) REFERENCES teams (id)
      )
    ''');

    // Таблица новостей
    await db.execute('''
      CREATE TABLE news(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        image_url TEXT,
        published_at TEXT NOT NULL,
        author TEXT,
        category TEXT,
        views INTEGER DEFAULT 0,
        likes INTEGER DEFAULT 0,
        comments INTEGER DEFAULT 0,
        related_teams TEXT,
        related_players TEXT
      )
    ''');

    // Таблица комментариев
    await db.execute('''
      CREATE TABLE comments(
        id TEXT PRIMARY KEY,
        target_id TEXT NOT NULL,
        type TEXT NOT NULL,
        user_id TEXT,
        user_name TEXT,
        user_avatar TEXT,
        content TEXT,
        created_at TEXT,
        likes INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Таблица лайков новостей
    await db.execute('''
      CREATE TABLE news_likes(
        id TEXT PRIMARY KEY,
        news_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (news_id) REFERENCES news (id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        UNIQUE(news_id, user_id)
      )
    ''');

    // Таблица лайков комментариев
    await db.execute('''
      CREATE TABLE comment_likes(
        id TEXT PRIMARY KEY,
        comment_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (comment_id) REFERENCES comments (id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        UNIQUE(comment_id, user_id)
      )
    ''');

    // Таблица просмотров новостей
    await db.execute('''
      CREATE TABLE news_views(
        id TEXT PRIMARY KEY,
        news_id TEXT NOT NULL,
        user_id TEXT,
        ip_address TEXT,
        viewed_at TEXT NOT NULL,
        FOREIGN KEY (news_id) REFERENCES news (id)
      )
    ''');

    await _insertInitialData(db);
  }

  Future<void> _insertInitialData(Database db) async {
    // ПОЛЬЗОВАТЕЛИ
    final users = [
      {
        'id': 'admin_1',
        'username': 'admin',
        'password': 'admin123',
        'email': 'admin@csportal.com',
        'avatar_url': 'https://i.pravatar.cc/150?img=1',
        'role': 'admin',
        'level': 50,
        'xp': 5000,
        'posts_count': 320,
        'comments_count': 5000,
        'joined_at': DateTime.now().toIso8601String(),
        'favorite_teams': jsonEncode(['navi', 'g2', 'vitality', 'faze']),
        'favorite_players': jsonEncode(['s1mple', 'zywoo', 'niko', 'monesy']),
        'badges':
            jsonEncode({'veteran': 1, 'active': 1, 'expert': 1, 'legend': 1}),
      },
      {
        'id': 'editor_1',
        'username': 'editor',
        'password': 'editor123',
        'email': 'editor@csportal.com',
        'avatar_url': 'https://i.pravatar.cc/150?img=2',
        'role': 'editor',
        'level': 25,
        'xp': 1800,
        'posts_count': 156,
        'comments_count': 890,
        'joined_at': DateTime.now().toIso8601String(),
        'favorite_teams': jsonEncode(['navi', 'g2']),
        'favorite_players': jsonEncode(['s1mple', 'niko']),
        'badges': jsonEncode({'veteran': 1, 'active': 1}),
      },
      {
        'id': 'moderator_1',
        'username': 'moderator',
        'password': 'mod123',
        'email': 'mod@csportal.com',
        'avatar_url': 'https://i.pravatar.cc/150?img=3',
        'role': 'moderator',
        'level': 35,
        'xp': 3200,
        'posts_count': 45,
        'comments_count': 2340,
        'joined_at': DateTime.now().toIso8601String(),
        'favorite_teams': jsonEncode(['navi', 'faze']),
        'favorite_players': jsonEncode(['s1mple', 'ropz']),
        'badges': jsonEncode({'veteran': 1, 'active': 1, 'expert': 1}),
      },
      {
        'id': 'user_1',
        'username': 'user',
        'password': 'user123',
        'email': 'user@example.com',
        'avatar_url': 'https://i.pravatar.cc/150?img=4',
        'role': 'user',
        'level': 5,
        'xp': 250,
        'posts_count': 2,
        'comments_count': 45,
        'joined_at': DateTime.now().toIso8601String(),
        'favorite_teams': jsonEncode(['navi']),
        'favorite_players': jsonEncode(['s1mple']),
        'badges': jsonEncode({'rookie': 1}),
      },
    ];
    for (var user in users) {
      await db.insert('users', user);
    }

    // КОМАНДЫ
    final teams = [
      {
        'id': 'navi',
        'name': 'Natus Vincere',
        'tag': 'NaVi',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0b/Natus_Vincere_Logo.svg/200px-Natus_Vincere_Logo.svg.png',
        'region': 'CIS',
        'ranking': 1,
        'earnings': 4250000,
        'wins': 215,
        'losses': 78,
        'maps_won': 485,
        'maps_lost': 245,
        'win_rate': 73.4,
        'achievements': jsonEncode(['PGL Major Stockholm 2021'])
      },
      {
        'id': 'faze',
        'name': 'FaZe Clan',
        'tag': 'FaZe',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4f/FaZe_Clan_logo.svg/200px-FaZe_Clan_logo.svg.png',
        'region': 'EU',
        'ranking': 2,
        'earnings': 3980000,
        'wins': 208,
        'losses': 82,
        'maps_won': 470,
        'maps_lost': 252,
        'win_rate': 71.7,
        'achievements': jsonEncode(['PGL Major Antwerp 2022'])
      },
      {
        'id': 'g2',
        'name': 'G2 Esports',
        'tag': 'G2',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/G2_Esports_logo.svg/200px-G2_Esports_logo.svg.png',
        'region': 'EU',
        'ranking': 3,
        'earnings': 3650000,
        'wins': 195,
        'losses': 88,
        'maps_won': 440,
        'maps_lost': 268,
        'win_rate': 68.9,
        'achievements': jsonEncode(['IEM Katowice 2023'])
      },
      {
        'id': 'vitality',
        'name': 'Team Vitality',
        'tag': 'VIT',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2d/Team_Vitality_logo.svg/200px-Team_Vitality_logo.svg.png',
        'region': 'EU',
        'ranking': 4,
        'earnings': 3420000,
        'wins': 188,
        'losses': 85,
        'maps_won': 425,
        'maps_lost': 260,
        'win_rate': 68.9,
        'achievements': jsonEncode(['BLAST Premier World Final 2022'])
      },
      {
        'id': 'heroic',
        'name': 'Heroic',
        'tag': 'Heroic',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/en/thumb/3/3c/Heroic_logo.svg/200px-Heroic_logo.svg.png',
        'region': 'EU',
        'ranking': 5,
        'earnings': 2850000,
        'wins': 178,
        'losses': 92,
        'maps_won': 402,
        'maps_lost': 278,
        'win_rate': 65.9,
        'achievements': jsonEncode(['BLAST Premier Fall 2022'])
      },
      {
        'id': 'liquid',
        'name': 'Team Liquid',
        'tag': 'Liquid',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3b/Team_Liquid_logo.svg/200px-Team_Liquid_logo.svg.png',
        'region': 'NA',
        'ranking': 6,
        'earnings': 3250000,
        'wins': 185,
        'losses': 95,
        'maps_won': 418,
        'maps_lost': 285,
        'win_rate': 66.1,
        'achievements': jsonEncode(['IEM Grand Slam'])
      },
      {
        'id': 'astralis',
        'name': 'Astralis',
        'tag': 'AST',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/7/73/Astralis_logo.svg/200px-Astralis_logo.svg.png',
        'region': 'EU',
        'ranking': 7,
        'earnings': 4750000,
        'wins': 235,
        'losses': 98,
        'maps_won': 530,
        'maps_lost': 295,
        'win_rate': 70.6,
        'achievements': jsonEncode(['4x Major Champions'])
      },
      {
        'id': 'cloud9',
        'name': 'Cloud9',
        'tag': 'C9',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/5/55/Cloud9_Logo.svg/200px-Cloud9_Logo.svg.png',
        'region': 'NA',
        'ranking': 8,
        'earnings': 2780000,
        'wins': 168,
        'losses': 88,
        'maps_won': 380,
        'maps_lost': 265,
        'win_rate': 65.6,
        'achievements': jsonEncode(['PGL Major Krakow 2017'])
      },
      {
        'id': 'ence',
        'name': 'ENCE',
        'tag': 'ENCE',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/ENCE_esports_logo.svg/200px-ENCE_esports_logo.svg.png',
        'region': 'EU',
        'ranking': 9,
        'earnings': 2150000,
        'wins': 152,
        'losses': 85,
        'maps_won': 345,
        'maps_lost': 248,
        'win_rate': 64.1,
        'achievements': jsonEncode(['IEM Dallas 2023'])
      },
      {
        'id': 'spirit',
        'name': 'Team Spirit',
        'tag': 'Spirit',
        'logo_url':
            'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/Team_Spirit_logo.svg/200px-Team_Spirit_logo.svg.png',
        'region': 'CIS',
        'ranking': 10,
        'earnings': 1980000,
        'wins': 145,
        'losses': 82,
        'maps_won': 330,
        'maps_lost': 242,
        'win_rate': 63.9,
        'achievements': jsonEncode(['IEM Katowice 2024'])
      },
    ];

    for (var team in teams) {
      await db.insert('teams', {
        'id': team['id'],
        'name': team['name'],
        'tag': team['tag'],
        'logo_url': team['logo_url'],
        'region': team['region'],
        'ranking': team['ranking'],
        'earnings': team['earnings'],
        'wins': team['wins'],
        'losses': team['losses'],
        'maps_won': team['maps_won'],
        'maps_lost': team['maps_lost'],
        'win_rate': team['win_rate'],
        'achievements': team['achievements'],
      });
    }

    // ИГРОКИ
    final players = [
      {
        'id': 's1mple',
        'nickname': 's1mple',
        'name': 'Oleksandr',
        'surname': 'Kostyliev',
        'photo_url':
            'https://img-cdn.hltv.org/playerbodyshot/0ZtK0dSYYQeP8TBlSXoQy-.png',
        'country': 'Ukraine',
        'team_id': 'navi',
        'role': 'AWPer',
        'rating': 1.28,
        'age': 25,
        'kd_ratio': 1.37,
        'adr': 88.5,
        'impact': 1.38
      },
      {
        'id': 'electronic',
        'nickname': 'electronic',
        'name': 'Denis',
        'surname': 'Sharipov',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/1.png',
        'country': 'Russia',
        'team_id': 'navi',
        'role': 'Rifler',
        'rating': 1.12,
        'age': 25,
        'kd_ratio': 1.18,
        'adr': 82.3,
        'impact': 1.15
      },
      {
        'id': 'b1t',
        'nickname': 'b1t',
        'name': 'Valeriy',
        'surname': 'Vakhovskiy',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/2.png',
        'country': 'Ukraine',
        'team_id': 'navi',
        'role': 'Rifler',
        'rating': 1.15,
        'age': 21,
        'kd_ratio': 1.22,
        'adr': 84.1,
        'impact': 1.18
      },
      {
        'id': 'ropz',
        'nickname': 'ropz',
        'name': 'Robin',
        'surname': 'Kool',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/5.png',
        'country': 'Estonia',
        'team_id': 'faze',
        'role': 'Rifler',
        'rating': 1.18,
        'age': 24,
        'kd_ratio': 1.25,
        'adr': 86.4,
        'impact': 1.22
      },
      {
        'id': 'broky',
        'nickname': 'broky',
        'name': 'Helvijs',
        'surname': 'Saukants',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/6.png',
        'country': 'Latvia',
        'team_id': 'faze',
        'role': 'AWPer',
        'rating': 1.12,
        'age': 22,
        'kd_ratio': 1.19,
        'adr': 78.3,
        'impact': 1.08
      },
      {
        'id': 'niko',
        'nickname': 'NiKo',
        'name': 'Nikola',
        'surname': 'Kovac',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/10.png',
        'country': 'Bosnia',
        'team_id': 'g2',
        'role': 'Rifler',
        'rating': 1.22,
        'age': 26,
        'kd_ratio': 1.31,
        'adr': 89.2,
        'impact': 1.35
      },
      {
        'id': 'monesy',
        'nickname': 'm0NESY',
        'name': 'Ilya',
        'surname': 'Osipov',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/11.png',
        'country': 'Russia',
        'team_id': 'g2',
        'role': 'AWPer',
        'rating': 1.19,
        'age': 18,
        'kd_ratio': 1.28,
        'adr': 82.5,
        'impact': 1.24
      },
      {
        'id': 'zywoo',
        'nickname': 'ZywOo',
        'name': 'Mathieu',
        'surname': 'Herbaut',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/15.png',
        'country': 'France',
        'team_id': 'vitality',
        'role': 'AWPer',
        'rating': 1.29,
        'age': 23,
        'kd_ratio': 1.40,
        'adr': 89.2,
        'impact': 1.41
      },
      {
        'id': 'apEX',
        'nickname': 'apEX',
        'name': 'Dan',
        'surname': 'Madesclaire',
        'photo_url': 'https://img-cdn.hltv.org/playerbodyshot/16.png',
        'country': 'France',
        'team_id': 'vitality',
        'role': 'IGL',
        'rating': 1.02,
        'age': 30,
        'kd_ratio': 1.05,
        'adr': 76.5,
        'impact': 0.98
      },
    ];

    for (var player in players) {
      final rating = player['rating'] as double;
      final kdRatio = player['kd_ratio'] as double;
      final kills = (rating * 8000).toInt();
      final deaths = (kills / kdRatio).toInt();
      final assists = (kills * 0.15).toInt();
      final headshots = (kills * 0.42).toInt();
      final mapsPlayed = (rating * 300).toInt();

      await db.insert('players', {
        'id': player['id'],
        'nickname': player['nickname'],
        'name': player['name'],
        'surname': player['surname'],
        'photo_url': player['photo'],
        'country': player['country'],
        'team_id': player['team_id'],
        'team_name': _getTeamName(_asString(player['team_id'])),
        'team_tag': _getTeamTag(_asString(player['team_id'])),
        'age': player['age'],
        'role': player['role'],
        'rating': rating,
        'kills': kills,
        'deaths': deaths,
        'assists': assists,
        'kd_ratio': kdRatio,
        'adr': player['adr'],
        'impact': player['impact'],
        'headshots': headshots,
        'headshot_percentage': 42.0,
        'maps_played': mapsPlayed,
        'achievements': jsonEncode([]),
      });
    }

    // НОВОСТИ
    final news = [
      {
        'id': 'news_1',
        'title': 's1mple returns to competitive play',
        'content':
            'The legendary AWPer is back in action after a short break...',
        'image_url': 'https://picsum.photos/800/400?random=1',
        'published_at':
            DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'author': 'HLTV Contributor',
        'category': 'transfers',
        'views': 0,
        'likes': 0,
        'comments': 0,
        'related_teams': jsonEncode(['navi']),
        'related_players': jsonEncode(['s1mple']),
      },
      {
        'id': 'news_2',
        'title': 'G2 sign new rifler',
        'content': 'The European powerhouse strengthens their roster...',
        'image_url': 'https://picsum.photos/800/400?random=2',
        'published_at':
            DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
        'author': 'Dust2.us',
        'category': 'transfers',
        'views': 0,
        'likes': 0,
        'comments': 0,
        'related_teams': jsonEncode(['g2']),
        'related_players': jsonEncode(['monesy']),
      },
      {
        'id': 'news_3',
        'title': 'NaVi vs G2 match results',
        'content': 'Exciting match ends with a victory...',
        'image_url': 'https://picsum.photos/800/400?random=3',
        'published_at':
            DateTime.now().subtract(const Duration(hours: 8)).toIso8601String(),
        'author': 'HLTV',
        'category': 'results',
        'views': 0,
        'likes': 0,
        'comments': 0,
        'related_teams': jsonEncode(['navi', 'g2']),
        'related_players': jsonEncode(['s1mple', 'niko']),
      },
    ];

    for (var item in news) {
      await db.insert('news', item);
    }
  }

  String _getTeamName(String teamId) {
    final names = {
      'navi': 'Natus Vincere',
      'faze': 'FaZe Clan',
      'g2': 'G2 Esports',
      'vitality': 'Team Vitality',
      'heroic': 'Heroic',
      'liquid': 'Team Liquid',
      'astralis': 'Astralis',
      'cloud9': 'Cloud9',
      'ence': 'ENCE',
      'spirit': 'Team Spirit',
    };
    return names[teamId] ?? teamId.toUpperCase();
  }

  String _getTeamTag(String teamId) {
    final tags = {
      'navi': 'NaVi',
      'faze': 'FaZe',
      'g2': 'G2',
      'vitality': 'VIT',
      'heroic': 'Heroic',
      'liquid': 'Liquid',
      'astralis': 'AST',
    };
    final upper = teamId.toUpperCase();
    return tags[teamId] ?? (upper.length <= 3 ? upper : upper.substring(0, 3));
  }

  // ========== CRUD ОПЕРАЦИИ ==========

  Future<User?> getUserByUsername(String username) async {
    final db = await database;
    final normalizedUsername = username.trim().toLowerCase();
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'LOWER(TRIM(username)) = ?',
      whereArgs: [normalizedUsername],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final u = maps[0];
    return User(
      id: _asString(u['id']),
      username: _asString(u['username']),
      email: _asString(u['email']),
      avatarUrl: _asString(u['avatar_url']),
      joinedAt: DateTime.tryParse(_asString(u['joined_at'])) ?? DateTime.now(),
      level: _asInt(u['level'], 1),
      xp: _asInt(u['xp']),
      postsCount: _asInt(u['posts_count']),
      commentsCount: _asInt(u['comments_count']),
      favoriteTeams: _decodeStringList(u['favorite_teams']),
      favoritePlayers: _decodeStringList(u['favorite_players']),
      badges: _decodeIntMap(u['badges']),
      role: _asString(u['role']).isEmpty ? 'user' : _asString(u['role']),
    );
  }

  Future<User?> getUserById(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final u = maps.first;
    return User(
      id: _asString(u['id']),
      username: _asString(u['username']),
      email: _asString(u['email']),
      avatarUrl: _asString(u['avatar_url']),
      joinedAt: DateTime.tryParse(_asString(u['joined_at'])) ?? DateTime.now(),
      level: _asInt(u['level'], 1),
      xp: _asInt(u['xp']),
      postsCount: _asInt(u['posts_count']),
      commentsCount: _asInt(u['comments_count']),
      favoriteTeams: _decodeStringList(u['favorite_teams']),
      favoritePlayers: _decodeStringList(u['favorite_players']),
      badges: _decodeIntMap(u['badges']),
      role: _asString(u['role']).isEmpty ? 'user' : _asString(u['role']),
    );
  }

  Future<void> createUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user);
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('users', data, where: 'id = ?', whereArgs: [userId]);
  }

  Future<List<Team>> getAllTeams() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('teams', orderBy: 'ranking ASC');
    return maps
        .map((map) => Team(
              id: _asString(map['id']),
              name: _asString(map['name']),
              tag: _asString(map['tag']),
              logoUrl: _asString(map['logo_url']),
              region: _asString(map['region']),
              ranking: _asInt(map['ranking']),
              earnings: _asInt(map['earnings']),
              wins: _asInt(map['wins']),
              losses: _asInt(map['losses']),
              mapsWon: _asInt(map['maps_won']),
              mapsLost: _asInt(map['maps_lost']),
              winRate: _asDouble(map['win_rate']),
              achievements: _decodeStringList(map['achievements']),
            ))
        .toList();
  }

  Future<Team?> getTeamById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('teams', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    final map = maps[0];
    return Team(
      id: _asString(map['id']),
      name: _asString(map['name']),
      tag: _asString(map['tag']),
      logoUrl: _asString(map['logo_url']),
      region: _asString(map['region']),
      ranking: _asInt(map['ranking']),
      earnings: _asInt(map['earnings']),
      wins: _asInt(map['wins']),
      losses: _asInt(map['losses']),
      mapsWon: _asInt(map['maps_won']),
      mapsLost: _asInt(map['maps_lost']),
      winRate: _asDouble(map['win_rate']),
      achievements: _decodeStringList(map['achievements']),
    );
  }

  Future<List<Player>> getPlayersByTeam(String teamId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('players', where: 'team_id = ?', whereArgs: [teamId]);
    return maps
        .map((map) => Player(
              id: _asString(map['id']),
              nickname: _asString(map['nickname']),
              name: _asString(map['name']),
              surname: _asString(map['surname']),
              photoUrl: _asString(map['photo_url']),
              country: _asString(map['country']),
              teamId: _asString(map['team_id']),
              teamName: _asString(map['team_name']),
              teamTag: _asString(map['team_tag']),
              age: _asInt(map['age']),
              role: _asString(map['role']),
              rating: _asDouble(map['rating']),
              kills: _asInt(map['kills']),
              deaths: _asInt(map['deaths']),
              assists: _asInt(map['assists']),
              kdRatio: _asDouble(map['kd_ratio']),
              adr: _asDouble(map['adr']),
              impact: _asDouble(map['impact']),
              headshots: _asInt(map['headshots']),
              headshotPercentage: _asDouble(map['headshot_percentage']),
              mapsPlayed: _asInt(map['maps_played']),
              achievements: _decodeStringList(map['achievements']),
            ))
        .toList();
  }

  Future<Player?> getPlayerById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('players', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    final map = maps[0];
    return Player(
      id: _asString(map['id']),
      nickname: _asString(map['nickname']),
      name: _asString(map['name']),
      surname: _asString(map['surname']),
      photoUrl: _asString(map['photo_url']),
      country: _asString(map['country']),
      teamId: _asString(map['team_id']),
      teamName: _asString(map['team_name']),
      teamTag: _asString(map['team_tag']),
      age: _asInt(map['age']),
      role: _asString(map['role']),
      rating: _asDouble(map['rating']),
      kills: _asInt(map['kills']),
      deaths: _asInt(map['deaths']),
      assists: _asInt(map['assists']),
      kdRatio: _asDouble(map['kd_ratio']),
      adr: _asDouble(map['adr']),
      impact: _asDouble(map['impact']),
      headshots: _asInt(map['headshots']),
      headshotPercentage: _asDouble(map['headshot_percentage']),
      mapsPlayed: _asInt(map['maps_played']),
      achievements: _decodeStringList(map['achievements']),
    );
  }

  Future<List<Player>> getAllPlayers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('players', orderBy: 'rating DESC');
    return maps
        .map((map) => Player(
              id: _asString(map['id']),
              nickname: _asString(map['nickname']),
              name: _asString(map['name']),
              surname: _asString(map['surname']),
              photoUrl: _asString(map['photo_url']),
              country: _asString(map['country']),
              teamId: _asString(map['team_id']),
              teamName: _asString(map['team_name']),
              teamTag: _asString(map['team_tag']),
              age: _asInt(map['age']),
              role: _asString(map['role']),
              rating: _asDouble(map['rating']),
              kills: _asInt(map['kills']),
              deaths: _asInt(map['deaths']),
              assists: _asInt(map['assists']),
              kdRatio: _asDouble(map['kd_ratio']),
              adr: _asDouble(map['adr']),
              impact: _asDouble(map['impact']),
              headshots: _asInt(map['headshots']),
              headshotPercentage: _asDouble(map['headshot_percentage']),
              mapsPlayed: _asInt(map['maps_played']),
              achievements: _decodeStringList(map['achievements']),
            ))
        .toList();
  }

  // ========== НОВОСТИ ==========
  Future<List<News>> getAllNews({int? limit}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'news',
      orderBy: 'published_at DESC',
      limit: limit,
    );

    final news = await Future.wait(
      maps.map((map) async {
        final id = _asString(map['id']);
        final likesCount = await getNewsLikes(id);
        final viewsCount = await getNewsViewsCount(id);
        final commentCount = (await getComments(id, 'news')).length;
        return _newsFromMap(
          map,
          likes: likesCount,
          views: viewsCount,
          comments: commentCount,
        );
      }),
    );

    return news;
  }

  Future<News?> getNewsById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'news',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;

    final likesCount = await getNewsLikes(id);
    final viewsCount = await getNewsViewsCount(id);
    final commentCount = (await getComments(id, 'news')).length;
    return _newsFromMap(
      maps.first,
      likes: likesCount,
      views: viewsCount,
      comments: commentCount,
    );
  }

  // ========== КОММЕНТАРИИ ==========
  Future<void> addComment(String targetId, String type, Comment comment) async {
    final db = await database;
    await db.insert('comments', {
      'id': comment.id,
      'target_id': targetId,
      'type': type,
      'user_id': comment.userId,
      'user_name': comment.userName,
      'user_avatar': comment.userAvatar,
      'content': comment.content,
      'created_at': comment.createdAt.toIso8601String(),
      'likes': 0,
    });
  }

  Future<List<Comment>> getComments(String targetId, String type) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'comments',
      where: 'target_id = ? AND type = ?',
      whereArgs: [targetId, type],
      orderBy: 'created_at DESC',
    );
    return maps
        .map((map) => Comment(
              id: _asString(map['id']),
              userId: _asString(map['user_id']),
              userName: _asString(map['user_name']),
              userAvatar: _asString(map['user_avatar']),
              content: _asString(map['content']),
              createdAt: DateTime.tryParse(_asString(map['created_at'])) ??
                  DateTime.now(),
              likes: _asInt(map['likes']),
              replies: [],
            ))
        .toList();
  }

  // ========== ЛАЙКИ НОВОСТЕЙ ==========
  Future<void> likeNews(String newsId, String userId) async {
    final db = await database;
    await db.insert('news_likes', {
      'id': 'like_${DateTime.now().millisecondsSinceEpoch}',
      'news_id': newsId,
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
    });

    final likesCount = await getNewsLikes(newsId);
    await db.update(
      'news',
      {'likes': likesCount},
      where: 'id = ?',
      whereArgs: [newsId],
    );
  }

  Future<void> unlikeNews(String newsId, String userId) async {
    final db = await database;
    await db.delete(
      'news_likes',
      where: 'news_id = ? AND user_id = ?',
      whereArgs: [newsId, userId],
    );

    final likesCount = await getNewsLikes(newsId);
    await db.update(
      'news',
      {'likes': likesCount},
      where: 'id = ?',
      whereArgs: [newsId],
    );
  }

  Future<int> getNewsLikes(String newsId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM news_likes WHERE news_id = ?',
      [newsId],
    );
    return _asInt(result.first['count']);
  }

  Future<bool> hasUserLikedNews(String newsId, String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM news_likes WHERE news_id = ? AND user_id = ?',
      [newsId, userId],
    );
    return _asInt(result.first['count']) > 0;
  }

  // ========== ЛАЙКИ КОММЕНТАРИЕВ ==========
  Future<void> likeComment(String commentId, String userId) async {
    final db = await database;
    await db.insert('comment_likes', {
      'id': 'clike_${DateTime.now().millisecondsSinceEpoch}',
      'comment_id': commentId,
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
    });

    final likesCount = await getCommentLikes(commentId);
    await db.update(
      'comments',
      {'likes': likesCount},
      where: 'id = ?',
      whereArgs: [commentId],
    );
  }

  Future<int> getCommentLikes(String commentId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM comment_likes WHERE comment_id = ?',
      [commentId],
    );
    return _asInt(result.first['count']);
  }

  // ========== ПРОСМОТРЫ НОВОСТЕЙ ==========
  Future<void> addNewsView(String newsId,
      {String? userId, String? ipAddress}) async {
    final db = await database;

    // Проверяем, не смотрел ли пользователь эту новость за последние 30 минут
    final thirtyMinutesAgo =
        DateTime.now().subtract(const Duration(minutes: 30));

    String whereClause = 'news_id = ? AND viewed_at > ?';
    List<dynamic> whereArgs = [newsId, thirtyMinutesAgo.toIso8601String()];

    if (userId != null) {
      whereClause += ' AND user_id = ?';
      whereArgs.add(userId);
    }

    final existingViews = await db.query(
      'news_views',
      where: whereClause,
      whereArgs: whereArgs,
    );

    if (existingViews.isNotEmpty) return;

    await db.insert('news_views', {
      'id': 'view_${DateTime.now().millisecondsSinceEpoch}',
      'news_id': newsId,
      'user_id': userId,
      'ip_address': ipAddress,
      'viewed_at': DateTime.now().toIso8601String(),
    });

    final viewsCount = await getNewsViewsCount(newsId);
    await db.update(
      'news',
      {'views': viewsCount},
      where: 'id = ?',
      whereArgs: [newsId],
    );
  }

  Future<int> getNewsViewsCount(String newsId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM news_views WHERE news_id = ?',
      [newsId],
    );
    return _asInt(result.first['count']);
  }

  Future<int> getTodayNewsViews(String newsId) async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM news_views WHERE news_id = ? AND viewed_at > ?',
      [newsId, startOfDay.toIso8601String()],
    );
    return _asInt(result.first['count']);
  }

  Future<void> createNews(Map<String, dynamic> newsData) async {
    final db = await database;
    final publishedAt = newsData['publishedAt'] is DateTime
        ? (newsData['publishedAt'] as DateTime).toIso8601String()
        : _asString(newsData['publishedAt']);
    await db.insert('news', {
      'id': _asString(newsData['id']),
      'title': _asString(newsData['title']),
      'content': _asString(newsData['content']),
      'image_url': _asString(newsData['imageUrl']),
      'published_at':
          publishedAt.isEmpty ? DateTime.now().toIso8601String() : publishedAt,
      'author': _asString(newsData['author']),
      'category': _asString(newsData['category']),
      'views': 0,
      'likes': 0,
      'comments': 0,
      'related_teams': jsonEncode(newsData['relatedTeams'] ?? []),
      'related_players': jsonEncode(newsData['relatedPlayers'] ?? []),
    });
  }

  Future<List<String>> getFavoriteTeams(String userId) async {
    final user = await getUserById(userId);
    return user?.favoriteTeams ?? [];
  }

  Future<List<String>> getFavoritePlayers(String userId) async {
    final user = await getUserById(userId);
    return user?.favoritePlayers ?? [];
  }

  Future<bool> isTeamFavorite(String userId, String teamId) async {
    final favorites = await getFavoriteTeams(userId);
    return favorites.contains(teamId);
  }

  Future<bool> isPlayerFavorite(String userId, String playerId) async {
    final favorites = await getFavoritePlayers(userId);
    return favorites.contains(playerId);
  }

  Future<void> toggleFavoriteTeam(String userId, String teamId) async {
    final db = await database;
    final user = await getUserById(userId);
    if (user == null) return;

    final favorites = [...user.favoriteTeams];
    if (favorites.contains(teamId)) {
      favorites.remove(teamId);
    } else {
      favorites.add(teamId);
    }

    await db.update(
      'users',
      {'favorite_teams': jsonEncode(favorites)},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> toggleFavoritePlayer(String userId, String playerId) async {
    final db = await database;
    final user = await getUserById(userId);
    if (user == null) return;

    final favorites = [...user.favoritePlayers];
    if (favorites.contains(playerId)) {
      favorites.remove(playerId);
    } else {
      favorites.add(playerId);
    }

    await db.update(
      'users',
      {'favorite_players': jsonEncode(favorites)},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateAvatarUrl(String userId, String avatarUrl) async {
    final db = await database;
    await db.update(
      'users',
      {'avatar_url': avatarUrl},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

}
