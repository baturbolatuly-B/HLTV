import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/player_card.dart';
import 'player_page.dart';

class TeamDetailPage extends StatefulWidget {
  final String teamId;
  const TeamDetailPage({super.key, required this.teamId});

  @override
  State<TeamDetailPage> createState() => _TeamDetailPageState();
}

class _TeamDetailPageState extends State<TeamDetailPage>
    with SingleTickerProviderStateMixin {
  late Future _teamFuture;
  late Future _playersFuture;
  late TabController _tabController;
  bool _isFavorite = false;
  bool _isFavLoading = false;

  @override
  void initState() {
    super.initState();
    _teamFuture = DataService().getTeamById(widget.teamId);
    _playersFuture = DataService().getTeamPlayers(widget.teamId);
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
    final fav = user.favoriteTeams.contains(widget.teamId);
    if (!mounted) return;
    setState(() => _isFavorite = fav);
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
    await DataService().toggleFavoriteTeam(user.id, widget.teamId);
    await AuthService().refreshCurrentUser();
    if (!mounted) return;
    setState(() {
      _isFavorite = !_isFavorite;
      _isFavLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _teamFuture,
        builder: (_, s) {
          if (s.connectionState == ConnectionState.waiting)
            return const LoadingWidget();
          if (s.hasError) return Center(child: Text('Error: ${s.error}'));
          final team = s.data;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: Colors.blue.shade900),
                      Positioned(
                        right: -30,
                        bottom: -30,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              team.tag,
                              style: const TextStyle(
                                fontSize: 48,
                                color: Colors.white30,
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
                              Text(
                                '#${team.ranking}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                team.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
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
                                      team.region,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.emoji_events,
                                    color: Colors.amber,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '\$${team.earnings}',
                                    style: const TextStyle(color: Colors.white),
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
                    tooltip: 'Favorite team',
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
                          _buildStat('WINS', team.wins.toString()),
                          _buildStat('LOSSES', team.losses.toString()),
                          _buildStat(
                            'WIN RATE',
                            '${team.winRate.toStringAsFixed(1)}%',
                          ),
                        ],
                      ),
                    ),
                    Container(
                      color: Theme.of(context).cardColor,
                      child: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'ROSTER'),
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
                    FutureBuilder(
                      future: _playersFuture,
                      builder: (_, s) {
                        if (!s.hasData) return const LoadingWidget();
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: s.data!.length,
                          itemBuilder: (_, i) => PlayerCard(
                            player: s.data![i],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PlayerPage(playerId: s.data![i].id),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Center(child: Text('Team statistics will appear here')),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(String l, String v) {
    return Column(
      children: [
        Text(
          v,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(l, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
