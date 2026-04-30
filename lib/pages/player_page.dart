import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import '../widgets/loading_widget.dart';

class PlayerPage extends StatefulWidget {
  final String playerId;
  const PlayerPage({super.key, required this.playerId});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage>
    with SingleTickerProviderStateMixin {
  late Future _playerFuture;
  late TabController _tabController;
  bool _isFavorite = false;
  bool _isFavLoading = false;

  @override
  void initState() {
    super.initState();
    _playerFuture = DataService().getPlayerById(widget.playerId);
    _tabController = TabController(length: 2, vsync: this);
    _loadFavoriteState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFavoriteState() async {
    final user = AuthService().currentUser;
    if (user == null) return;
    if (!mounted) return;
    setState(() => _isFavorite = user.favoritePlayers.contains(widget.playerId));
  }

  Future<void> _toggleFavorite() async {
    final user = AuthService().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login to save favorites')),
      );
      return;
    }
    setState(() => _isFavLoading = true);
    await DataService().toggleFavoritePlayer(user.id, widget.playerId);
    await AuthService().refreshCurrentUser();
    if (!mounted) return;
    setState(() {
      _isFavorite = !_isFavorite;
      _isFavLoading = false;
    });
  }

  Color _ratingColor(double r) {
    if (r >= 1.20) return Colors.green;
    if (r >= 1.10) return Colors.lightGreen;
    if (r >= 1.00) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _playerFuture,
        builder: (_, s) {
          if (s.connectionState == ConnectionState.waiting)
            return const LoadingWidget();
          if (s.hasError) return Center(child: Text('Error: ${s.error}'));
          final p = s.data;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _ratingColor(p.rating).withOpacity(0.8),
                              _ratingColor(p.rating).withOpacity(0.4),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Image.network(
                          p.photoUrl,
                          height: 250,
                          errorBuilder: (_, __, ___) => Container(
                            height: 250,
                            width: 250,
                            color: Colors.transparent,
                            child: Center(
                              child: Text(
                                p.nickname[0],
                                style: const TextStyle(
                                  fontSize: 100,
                                  color: Colors.white30,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _ratingColor(p.rating),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Rating ${p.rating.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                p.nickname,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                p.fullName,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 20,
                                    color: Colors.grey,
                                    child: Center(
                                      child: Text(
                                        p.country.substring(0, 2),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    p.country,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(width: 16),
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
                                      p.teamTag,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: _isFavLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                          ),
                    onPressed: _isFavLoading ? null : _toggleFavorite,
                    tooltip: 'Favorite player',
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Container(
                      color: Theme.of(context).cardColor,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildQuickStat('Age', p.age.toString()),
                          _buildQuickStat('Role', p.role),
                          _buildQuickStat('K/D', p.kdRatio.toStringAsFixed(2)),
                        ],
                      ),
                    ),
                    Container(
                      color: Theme.of(context).cardColor,
                      child: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'OVERVIEW'),
                          Tab(text: 'STATS'),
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
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildStatRow('Kills', p.kills.toString()),
                                _buildStatRow('Deaths', p.deaths.toString()),

                                _buildStatRow('Assists', p.assists.toString()),
                                _buildStatRow(
                                  'Headshots',
                                  '${p.headshots} (${p.headshotPercentage.toStringAsFixed(1)}%)',
                                ),
                                _buildStatRow('ADR', p.adr.toStringAsFixed(1)),
                                _buildStatRow(
                                  'Impact',
                                  p.impact.toStringAsFixed(2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ACHIEVEMENTS',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                ...p.achievements.map(
                                  (a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.emoji_events,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(a)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Center(child: Text('Detailed statistics will appear here')),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickStat(String l, String v) {
    return Column(
      children: [
        Text(
          v,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(l, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStatRow(String l, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l),
          Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
