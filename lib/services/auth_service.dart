import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  String _normalizeUsername(String value) => value.trim().toLowerCase();
  final DatabaseService _db = DatabaseService();

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String username, String password) async {
    final normalizedUsername = _normalizeUsername(username);
    if (normalizedUsername.isEmpty || password.isEmpty) return false;

    final db = await _db.database;
    final rows = await db.query(
      'users',
      columns: ['id', 'username', 'password'],
      where: 'LOWER(TRIM(username)) = ?',
      whereArgs: [normalizedUsername],
      limit: 1,
    );
    if (rows.isEmpty) return false;

    final row = rows.first;
    final storedPassword = row['password'] as String?;
    if (storedPassword == null || storedPassword != password) return false;

    final userId = row['id'] as String?;
    if (userId == null) return false;

    _currentUser = await _db.getUserById(userId);
    return _currentUser != null;
  }

  Future<bool> register(String username, String email, String password) async {
    final normalizedUsername = username.trim();
    final normalizedEmail = email.trim();
    if (normalizedUsername.isEmpty || normalizedEmail.isEmpty || password.isEmpty) {
      return false;
    }

    final existing = await _db.getUserByUsername(normalizedUsername);
    if (existing != null) {
      return false;
    }

    final newUser = {
      'id': 'user_${DateTime.now().millisecondsSinceEpoch}',
      'username': normalizedUsername,
      'password': password,
      'email': normalizedEmail,
      'avatar_url':
          'https://i.pravatar.cc/150?img=${DateTime.now().millisecondsSinceEpoch}',
      'role': 'user',
      'level': 1,
      'xp': 0,
      'posts_count': 0,
      'comments_count': 0,
      'joined_at': DateTime.now().toIso8601String(),
      'favorite_teams': '[]',
      'favorite_players': '[]',
      'badges': '{"rookie":1}',
    };

    try {
      await _db.createUser(newUser);
      _currentUser = await _db.getUserByUsername(normalizedUsername);
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_currentUser == null) return false;

    final sanitized = Map<String, dynamic>.from(data);
    if (sanitized.containsKey('username') && sanitized['username'] is String) {
      sanitized['username'] = (sanitized['username'] as String).trim();
    }
    if (sanitized.containsKey('email') && sanitized['email'] is String) {
      sanitized['email'] = (sanitized['email'] as String).trim();
    }
    if (sanitized.containsKey('avatar_url') && sanitized['avatar_url'] is String) {
      sanitized['avatar_url'] = (sanitized['avatar_url'] as String).trim();
    }

    try {
      await _db.updateUser(_currentUser!.id, sanitized);
      _currentUser = await _db.getUserById(_currentUser!.id);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> refreshCurrentUser() async {
    if (_currentUser == null) return;
    _currentUser = await _db.getUserById(_currentUser!.id);
  }
}
