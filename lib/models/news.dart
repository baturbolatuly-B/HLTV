class News {
  final String id;
  final String title;
  final String content;
  final String imageUrl;
  final DateTime publishedAt;
  final String author;
  final String category;
  final int views;
  final int likes;
  final int comments;
  final List<String> relatedTeams;
  final List<String> relatedPlayers;

  News({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.publishedAt,
    required this.author,
    required this.category,
    this.views = 0,
    this.likes = 0,
    this.comments = 0,
    this.relatedTeams = const [],
    this.relatedPlayers = const [],
  });
}
