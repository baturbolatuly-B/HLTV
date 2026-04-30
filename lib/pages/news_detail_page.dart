import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/comments_section.dart';
import '../models/news.dart'; // ДОБАВЬ ЭТУ СТРОКУ!!!
import 'team_detail_page.dart';
import 'player_page.dart';

class NewsDetailPage extends StatefulWidget {
  final String newsId;
  const NewsDetailPage({super.key, required this.newsId});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  late Future<News> _newsFuture;
  bool _isLiked = false;
  int _likesCount = 0;
  int _viewsCount = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadNews();
    _checkIfLiked();
    _registerView();
  }

  Future<void> _registerView() async {
    final user = AuthService().currentUser;
    await DataService().addNewsView(widget.newsId, userId: user?.id);
    final views = await DataService().getNewsViewsCount(widget.newsId);
    if (!mounted) return;
    setState(() => _viewsCount = views);
  }

  Future<void> _loadNews() async {
    _newsFuture = DataService().getNewsById(widget.newsId);
    final news = await _newsFuture;
    if (!mounted) return;
    setState(() {
      _likesCount = news.likes;
      _viewsCount = news.views;
    });
  }

  Future<void> _checkIfLiked() async {
    final user = AuthService().currentUser;
    if (user != null) {
      final liked =
          await DataService().hasUserLikedNews(widget.newsId, user.id);
      setState(() => _isLiked = liked);
    }
  }

  Future<void> _toggleLike() async {
    final user = AuthService().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to like')),
      );
      return;
    }

    setState(() => _isLoading = true);

    if (_isLiked) {
      await DataService().unlikeNews(widget.newsId, user.id);
      setState(() {
        _isLiked = false;
        _likesCount--;
      });
    } else {
      await DataService().likeNews(widget.newsId, user.id);
      setState(() {
        _isLiked = true;
        _likesCount++;
      });
    }

    setState(() => _isLoading = false);
  }

  String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${d.day}.${d.month}.${d.year}';
  }

  String _formatNumber(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  String _getTeamName(String id) {
    switch (id.toLowerCase()) {
      case 'navi':
        return 'NaVi';
      case 'g2':
        return 'G2';
      case 'vitality':
        return 'Vitality';
      case 'faze':
        return 'FaZe';
      case 'astralis':
        return 'Astralis';
      case 'liquid':
        return 'Liquid';
      case 'heroic':
        return 'Heroic';
      case 'cloud9':
        return 'Cloud9';
      case 'ence':
        return 'ENCE';
      case 'spirit':
        return 'Spirit';
      default:
        return id;
    }
  }

  String _getPlayerName(String id) {
    switch (id.toLowerCase()) {
      case 's1mple':
        return 's1mple';
      case 'zywoo':
        return 'ZywOo';
      case 'niko':
        return 'NiKo';
      case 'monesy':
        return 'm0NESY';
      case 'ropz':
        return 'ropz';
      case 'electronic':
        return 'electronic';
      case 'b1t':
        return 'b1t';
      case 'broky':
        return 'broky';
      case 'apEX':
        return 'apEX';
      default:
        return id;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'transfers':
        return Colors.orange;
      case 'results':
        return Colors.green;
      case 'interviews':
        return Colors.purple;
      case 'rumors':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<News>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading article...');
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadNews();
                      });
                    },
                    child: const Text('RETRY'),
                  ),
                ],
              ),
            );
          }

          final news = snapshot.data!;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        news.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[900],
                            child: const Center(
                              child: Icon(Icons.broken_image,
                                  size: 64, color: Colors.white54),
                            ),
                          );
                        },
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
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
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(
                            _isLiked ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                          ),
                    onPressed: _toggleLike,
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: 'CS:GO Portal — ${news.title}'),
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link copied to clipboard')),
                      );
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Категория
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(news.category),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          news.category.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Заголовок
                      Text(
                        news.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),

                      // Автор и статистика
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(
                              'https://i.pravatar.cc/100?img=${news.author.hashCode}',
                            ),
                            child: const Icon(Icons.person, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  news.author,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                Text(
                                  'Staff Writer',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          // Лайки и просмотры
                          Row(
                            children: [
                              const Icon(Icons.favorite,
                                  size: 16, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                _formatNumber(_likesCount),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(Icons.remove_red_eye,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                _formatNumber(_viewsCount),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Дата публикации
                      Text(
                        _formatDate(news.publishedAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Divider(height: 32),

                      // Контент
                      Text(
                        news.content,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                            ),
                      ),

                      const SizedBox(height: 24),

                      // RELATED - команды и игроки
                      if (news.relatedTeams.isNotEmpty ||
                          news.relatedPlayers.isNotEmpty) ...[
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'RELATED',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (news.relatedTeams.isNotEmpty) ...[
                          const Text(
                            'Teams:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: news.relatedTeams.map<Widget>((teamId) {
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          TeamDetailPage(teamId: teamId),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.blue),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.group,
                                          size: 16, color: Colors.blue),
                                      const SizedBox(width: 8),
                                      Text(
                                        _getTeamName(teamId),
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (news.relatedPlayers.isNotEmpty) ...[
                          const Text(
                            'Players:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                news.relatedPlayers.map<Widget>((playerId) {
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          PlayerPage(playerId: playerId),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.person,
                                          size: 16, color: Colors.green),
                                      const SizedBox(width: 8),
                                      Text(
                                        _getPlayerName(playerId),
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],

                      const SizedBox(height: 32),

                      // Секция комментариев
                      CommentsSection(
                        targetId: widget.newsId,
                        type: 'news',
                        initialComments: const [],
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
