import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/map_pool_widget.dart';
import '../widgets/comments_section.dart'; // ДОБАВЛЯЕМ ИМПОРТ
import '../models/user.dart'; // ДОБАВЛЯЕМ ИМПОРТ
import 'team_detail_page.dart';

class MatchDetailPage extends StatefulWidget {
  final String matchId;
  const MatchDetailPage({super.key, required this.matchId});

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage>
    with SingleTickerProviderStateMixin {
  late Future _matchFuture;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _matchFuture = DataService().getMatchById(widget.matchId);
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // МЕТОД ДЛЯ ГЕНЕРАЦИИ МОК-КОММЕНТАРИЕВ
  List<Comment> _generateMockComments() {
    return [
      Comment(
        id: '1',
        userId: 'user_1',
        userName: 'CSGO_Fan',
        userAvatar: 'https://picsum.photos/100/100?random=1',
        content: 'What a match! Both teams playing amazingly!',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        likes: 42,
        replies: [],
      ),
      Comment(
        id: '2',
        userId: 'user_2',
        userName: 'NaviFan',
        userAvatar: 'https://picsum.photos/100/100?random=2',
        content: 'Let\'s go NaVi! s1mple is on fire!',
        createdAt: DateTime.now().subtract(
          const Duration(hours: 1, minutes: 30),
        ),
        likes: 28,
        replies: [],
      ),
      Comment(
        id: '3',
        userId: 'user_3',
        userName: 'G2_Army',
        userAvatar: 'https://picsum.photos/100/100?random=3',
        content: 'Great game! Can\'t wait for the next map!',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 15,
        replies: [],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _matchFuture,
        builder: (_, s) {
          if (s.connectionState == ConnectionState.waiting)
            return const LoadingWidget();
          if (s.hasError) return Center(child: Text('Error: ${s.error}'));
          final m = s.data;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: m.isLive ? Colors.red : null,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          m.isLive ? Colors.red : Colors.blue,
                          m.isLive ? Colors.red.shade900 : Colors.blue.shade900,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              m.tournamentName,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              m.tournamentStage,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTeamHeader(m.homeTeam, m),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    m.format.toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                Expanded(
                                  child: _buildTeamHeader(
                                    m.awayTeam,
                                    m,
                                    away: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    if (m.homeTeam.pickedMaps != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: MapPoolWidget(
                          pickedMaps: [
                            ...?m.homeTeam.pickedMaps,
                            ...?m.awayTeam.pickedMaps,
                          ],
                          bannedMaps: [
                            ...?m.homeTeam.bannedMaps,
                            ...?m.awayTeam.bannedMaps,
                          ],
                        ),
                      ),
                    Container(
                      color: Theme.of(context).cardColor,
                      child: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'OVERVIEW'),
                          Tab(text: 'LIVE'),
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
                    // OVERVIEW TAB
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildInfoRow(
                                  Icons.calendar_today,
                                  'Date',
                                  m.formattedDate,
                                ),
                                _buildInfoRow(
                                  Icons.access_time,
                                  'Time',
                                  m.time,
                                ),
                                _buildInfoRow(
                                  Icons.link,
                                  'Stream',
                                  m.streamUrl ?? 'TBD',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'MAPS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (m.maps != null)
                          ...m.maps.map((map) => _buildMapCard(map)),

                        // ============ ВОТ ЗДЕСЬ ДОБАВЛЯЕМ КОММЕНТАРИИ В КОНЦЕ ============
                        const SizedBox(height: 24),
                        CommentsSection(
                          targetId: widget.matchId,
                          type: 'match',
                          initialComments: _generateMockComments(),
                        ),
                        const SizedBox(height: 32),
                        // ============ КОНЕЦ ДОБАВЛЕННЫХ КОММЕНТАРИЕВ ============
                      ],
                    ),
                    // LIVE TAB
                    Center(
                      child: Text(
                        m.isLive
                            ? 'Live events will appear here'
                            : 'Match not started',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTeamHeader(t, m, {bool away = false}) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TeamDetailPage(teamId: t.teamId)),
      ),
      child: Column(
        crossAxisAlignment: away
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            t.teamTag,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            t.teamName,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            t.score.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String l, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text('$l:'),
          const Spacer(),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildMapCard(m) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(flex: 2, child: Text(m.mapName)),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${m.homeTeamScore}'),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(':'),
                  ),
                  Text('${m.awayTeamScore}'),
                ],
              ),
            ),
            Expanded(
              flex: 1,
              child: m.isFinished
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : const Text('LIVE', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
