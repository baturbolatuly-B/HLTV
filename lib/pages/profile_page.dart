import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import 'login_page.dart';
import 'create_news_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;

    // Проверка на null - если пользователь не авторизован, показываем страницу логина
    if (!auth.isAuthenticated || user == null) {
      return const LoginPage();
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.7),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      GestureDetector(
                        onTap: () => _showAvatarSourceSheet(context),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: _avatarImageProvider(user.avatarUrl),
                              backgroundColor: Colors.white24,
                              child: _avatarImageProvider(user.avatarUrl) == null
                                  ? Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                      ),
                                      child: Text(
                                        user.username.isNotEmpty
                                            ? user.username[0].toUpperCase()
                                            : '?',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.photo_camera,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.username,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${user.role.toUpperCase()} • ${user.levelTitle}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildStat('Level', user.level.toString()),
                          _buildStat('XP', '${user.xp}/${user.level * 100}'),
                          _buildStat('Posts', user.postsCount.toString()),
                          _buildStat('Comments', user.commentsCount.toString()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 200,
                        child: LinearProgressIndicator(
                          value: user.xpProgress,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.amber,
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (user.isEditor)
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CreateNewsPage()),
                    ).then((_) => setState(() {}));
                  },
                ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () => _showEditProfileDialog(context, user),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () {
                  auth.logout();
                  setState(() {});
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                Container(
                  color: Theme.of(context).cardColor,
                  child: TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'FAVORITES'),
                      Tab(text: 'BADGES'),
                      Tab(text: 'ACTIVITY'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFavoritesTab(user),
                _buildBadgesTab(user),
                _buildActivityTab(user),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab(User user) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (user.favoriteTeams.isNotEmpty) ...[
          const Text(
            'Favorite Teams',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: user.favoriteTeams
                .map(
                  (teamId) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: Text(
                      _teamLabel(teamId),
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
        ],
        if (user.favoritePlayers.isNotEmpty) ...[
          const Text(
            'Favorite Players',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: user.favoritePlayers
                .map(
                  (playerId) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Text(
                      _playerLabel(playerId),
                      style: const TextStyle(color: Colors.green),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        if (user.favoriteTeams.isEmpty && user.favoritePlayers.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No favorites yet. Like teams and players to see them here!',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBadgesTab(User user) {
    final badges = {
      'rookie': 'New Member',
      'active': 'Active Participant',
      'veteran': 'Veteran',
      'expert': 'Expert Analyst',
      'legend': 'Community Legend',
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...badges.entries.map(
          (entry) => ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: user.badges.containsKey(entry.key)
                    ? Colors.amber
                    : Colors.grey.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emoji_events,
                color: user.badges.containsKey(entry.key)
                    ? Colors.amber
                    : Colors.grey,
              ),
            ),
            title: Text(entry.value),
            subtitle: Text(
              user.badges.containsKey(entry.key) ? 'Earned' : 'Not yet earned',
            ),
            trailing: user.badges.containsKey(entry.key)
                ? const Icon(Icons.check_circle, color: Colors.green)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTab(User user) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Member since'),
                  trailing: Text(
                    '${user.joinedAt.day}.${user.joinedAt.month}.${user.joinedAt.year}',
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.comment),
                  title: const Text('Total comments'),
                  trailing: Text(user.commentsCount.toString()),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.article),
                  title: const Text('Posts created'),
                  trailing: Text(user.postsCount.toString()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  String _teamLabel(String id) {
    switch (id.toLowerCase()) {
      case 'navi':
        return 'Natus Vincere';
      case 'faze':
        return 'FaZe Clan';
      case 'g2':
        return 'G2 Esports';
      case 'vitality':
        return 'Team Vitality';
      case 'heroic':
        return 'Heroic';
      case 'liquid':
        return 'Team Liquid';
      case 'astralis':
        return 'Astralis';
      case 'cloud9':
        return 'Cloud9';
      case 'ence':
        return 'ENCE';
      case 'spirit':
        return 'Team Spirit';
      default:
        return id.toUpperCase();
    }
  }

  String _playerLabel(String id) {
    switch (id.toLowerCase()) {
      case 's1mple':
        return 's1mple';
      case 'electronic':
        return 'electronic';
      case 'b1t':
        return 'b1t';
      case 'ropz':
        return 'ropz';
      case 'broky':
        return 'broky';
      case 'niko':
        return 'NiKo';
      case 'monesy':
        return 'm0NESY';
      case 'zywoo':
        return 'ZywOo';
      case 'apex':
        return 'apEX';
      default:
        return id;
    }
  }

  void _showEditProfileDialog(BuildContext context, User user) {
    final usernameController = TextEditingController(text: user.username);
    final emailController = TextEditingController(text: user.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              Text(
                'Avatar changes through the profile photo tap only.',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await AuthService().updateProfile({
                'username': usernameController.text,
                'email': emailController.text,
              });
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  ImageProvider? _avatarImageProvider(String value) {
    final avatar = value.trim();
    if (avatar.isEmpty) return null;
    if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
      return NetworkImage(avatar);
    }
    final file = File(avatar);
    if (file.existsSync()) {
      return FileImage(file);
    }
    return null;
  }

  Future<void> _showAvatarSourceSheet(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAvatar(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (image == null) return;

    final auth = AuthService();
    final current = auth.currentUser;
    if (current == null) return;

    final success = await auth.updateProfile({'avatar_url': image.path});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Profile photo updated' : 'Failed to update profile photo',
        ),
      ),
    );
    setState(() {});
  }
}
