import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/team_card.dart';
import '../widgets/loading_widget.dart';
import 'team_detail_page.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future _teamsFuture;
  String _region = 'all';
  final List<String> _regions = ['all', 'EU', 'CIS', 'NA'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _regions.length, vsync: this);
    _tabController.addListener(_onTabChange);
    _refresh();
  }

  void _onTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _region = _regions[_tabController.index];
        _refresh();
      });
    }
  }

  Future<void> _refresh() async {
    // Изменили на Future<void>
    setState(() => _teamsFuture = DataService().getTeams(region: _region));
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
        title: const Text('TEAMS'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _regions.map((r) => Tab(child: Text(r.toUpperCase()))).toList(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh, // Теперь работает
        child: FutureBuilder(
          future: _teamsFuture,
          builder: (_, s) {
            if (s.connectionState == ConnectionState.waiting)
              return const LoadingWidget();
            if (s.hasError) return Center(child: Text('Error: ${s.error}'));
            final teams = s.data as List;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: teams.length,
              itemBuilder: (_, i) => TeamCard(
                team: teams[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeamDetailPage(teamId: teams[i].id),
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
