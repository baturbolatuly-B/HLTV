import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/news_card.dart';
import '../widgets/loading_widget.dart';
import 'news_detail_page.dart';

class NewsPage extends StatefulWidget {
  final String? initialCategory;
  const NewsPage({super.key, this.initialCategory});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future _newsFuture;
  String _category = 'all';
  final List<String> _categories = [
    'all',
    'transfers',
    'results',
    'interviews',
    'rumors',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null &&
        _categories.contains(widget.initialCategory)) {
      _category = widget.initialCategory!;
    }
    int initialIndex = _categories.indexOf(_category);
    if (initialIndex < 0) initialIndex = 0;

    _tabController = TabController(
      length: _categories.length,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabController.addListener(_onTabChange);
    _refresh();
  }

  void _onTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _category = _categories[_tabController.index];
        _refresh();
      });
    }
  }

  Future<void> _refresh() async {
    setState(() => _newsFuture = DataService().getNews(limit: 50));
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
        title: const Text('NEWS'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _categories
              .map((c) => Tab(child: Text(c.toUpperCase())))
              .toList(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder(
          future: _newsFuture,
          builder: (_, s) {
            if (s.connectionState == ConnectionState.waiting)
              return const LoadingWidget();
            if (s.hasError) return Center(child: Text('Error: ${s.error}'));
            final news = s.data as List;
            final filteredNews = _category == 'all'
                ? news
                : news.where((n) => n.category == _category).toList();

            if (filteredNews.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No news in this category',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredNews.length,
              itemBuilder: (_, i) => NewsCard(
                news: filteredNews[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewsDetailPage(newsId: filteredNews[i].id),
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
