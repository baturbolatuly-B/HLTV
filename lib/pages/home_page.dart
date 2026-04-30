import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/news_card.dart';
import '../widgets/match_card.dart';
import '../widgets/live_match_ticker.dart';
import '../widgets/loading_widget.dart';
import 'news_page.dart';
import 'matches_page.dart';
import 'team_page.dart';
import 'profile_page.dart'; // Добавляем импорт
import 'news_detail_page.dart';
import 'match_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late Future _liveMatchesFuture;
  late Future _upcomingMatchesFuture;
  late Future _newsFuture;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _liveMatchesFuture = DataService().getMatches(status: 'live');
      _upcomingMatchesFuture = DataService().getMatches(status: 'upcoming');
      _newsFuture = DataService().getNews(limit: 5);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeContent(),
          const NewsPage(),
          const MatchesPage(),
          const TeamPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          if (i == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
          } else {
            setState(() => _selectedIndex = i);
          }
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'News'),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports),
            label: 'Matches',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Teams'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            flexibleSpace: const FlexibleSpaceBar(
              title: Text('CS:GO PORTAL'),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2A4EB0)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: FutureBuilder(
              future: _liveMatchesFuture,
              builder: (_, s) {
                if (!s.hasData) return const SizedBox(height: 100);
                return LiveMatchTicker(
                  liveMatches: s.data ?? [],
                  onMatchSelected: (m) => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchDetailPage(matchId: m.id),
                    ),
                  ),
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Text(
                  'UPCOMING MATCHES',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                FutureBuilder(
                  future: _upcomingMatchesFuture,
                  builder: (_, s) {
                    if (s.connectionState == ConnectionState.waiting) {
                      return const LoadingWidget();
                    }
                    if (s.hasError) {
                      return Center(child: Text('Error: ${s.error}'));
                    }
                    return Column(
                      children: (s.data as List)
                          .take(3)
                          .map(
                            (m) => MatchCard(
                              match: m,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      MatchDetailPage(matchId: m.id),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'LATEST NEWS',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                FutureBuilder(
                  future: _newsFuture,
                  builder: (_, s) {
                    if (s.connectionState == ConnectionState.waiting) {
                      return const LoadingWidget();
                    }
                    if (s.hasError) {
                      return Center(child: Text('Error: ${s.error}'));
                    }
                    return Column(
                      children: (s.data as List)
                          .map(
                            (n) => NewsCard(
                              news: n,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NewsDetailPage(newsId: n.id),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
