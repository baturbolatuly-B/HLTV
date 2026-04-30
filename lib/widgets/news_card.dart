import 'package:flutter/material.dart';
import '../models/news.dart';
import '../pages/team_detail_page.dart';
import '../pages/player_page.dart';
import '../pages/news_page.dart';

class NewsCard extends StatelessWidget {
  final News news;
  final VoidCallback onTap;

  const NewsCard({super.key, required this.news, required this.onTap});

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) {
      final hours = now.difference(date).inHours;
      if (hours == 0) return '${now.difference(date).inMinutes} min ago';
      return '$hours hours ago';
    }
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    return '${date.day}.${date.month}.${date.year}';
  }

  String _formatNumber(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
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

  void _onCategoryTap(String category, BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewsPage(initialCategory: category)),
    );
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
      case 'twistzz':
        return 'Twistzz';
      default:
        return id;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Stack(
                children: [
                  Image.network(
                    news.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: GestureDetector(
                      onTap: () => _onCategoryTap(news.category, context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(news.category),
                          borderRadius: BorderRadius.circular(20),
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
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundImage: NetworkImage(
                          'https://picsum.photos/50/50?random=${news.author.hashCode}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              news.author,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              _formatDate(news.publishedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_border,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _formatNumber(news.likes),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.mode_comment_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _formatNumber(news.comments),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),

                  if (news.relatedTeams.isNotEmpty ||
                      news.relatedPlayers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (news.relatedTeams.isNotEmpty) ...[
                          const Text(
                            'Teams:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          ...news.relatedTeams.map<Widget>(
                            (teamId) => GestureDetector(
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
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.blue,
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  _getTeamName(teamId),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (news.relatedPlayers.isNotEmpty) ...[
                          const Text(
                            'Players:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                          ...news.relatedPlayers.map<Widget>(
                            (playerId) => GestureDetector(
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
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.green,
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  _getPlayerName(playerId),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],

                  // Тег категории внизу
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _onCategoryTap(news.category, context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(
                          news.category,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _getCategoryColor(news.category),
                          width: 0.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tag,
                            size: 12,
                            color: _getCategoryColor(news.category),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            news.category.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getCategoryColor(news.category),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
