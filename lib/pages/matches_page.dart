import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/match_card.dart';
import '../widgets/loading_widget.dart';
import 'match_detail_page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future _matchesFuture;
  String _status = 'all';
  final List<String> _statuses = ['all', 'live', 'upcoming', 'finished'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statuses.length, vsync: this);
    _tabController.addListener(_onTabChange);
    _refresh();
  }

  void _onTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _status = _statuses[_tabController.index];
        _refresh();
      });
    }
  }

  Future<void> _refresh() async {
    // Изменили на Future<void>
    setState(
      () => _matchesFuture = DataService().getMatches(
        status: _status == 'all' ? null : _status,
      ),
    );
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MATCHES'),
        bottom: TabBar(
          controller: _tabController,
          tabs: _statuses
              .map((s) => Tab(child: Text(s.toUpperCase())))
              .toList(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh, // Теперь работает
        child: FutureBuilder(
          future: _matchesFuture,
          builder: (_, s) {
            if (s.connectionState == ConnectionState.waiting)
              return const LoadingWidget();
            if (s.hasError) return Center(child: Text('Error: ${s.error}'));
            final matches = s.data as List;
            if (matches.isEmpty) return const Center(child: Text('No matches'));
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: matches.length,
              itemBuilder: (_, i) => MatchCard(
                match: matches[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MatchDetailPage(matchId: matches[i].id),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
