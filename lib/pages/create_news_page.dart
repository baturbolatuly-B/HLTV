import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';

class CreateNewsPage extends StatefulWidget {
  const CreateNewsPage({super.key});

  @override
  State<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends State<CreateNewsPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _authorController = TextEditingController();
  String _selectedCategory = 'transfers';
  String _selectedImageUrl = '';
  List<String> _selectedTeams = [];
  List<String> _selectedPlayers = [];

  final List<String> _categories = [
    'transfers',
    'results',
    'interviews',
    'rumors',
  ];
  final List<String> _availableTeams = [
    'navi',
    'g2',
    'vitality',
    'faze',
    'astralis',
  ];
  final List<String> _availablePlayers = [
    's1mple',
    'zywoo',
    'niko',
    'monesy',
    'ropz',
    'twistzz',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    _authorController.text = user?.username ?? 'Anonymous';
  }

  Future<void> _submitNews() async {
    if (!_formKey.currentState!.validate()) return;

    final newNews = {
      'id': 'news_${DateTime.now().millisecondsSinceEpoch}',
      'title': _titleController.text,
      'content': _contentController.text,
      'imageUrl': _selectedImageUrl.isNotEmpty
          ? _selectedImageUrl
          : 'https://picsum.photos/800/400?random=${DateTime.now().millisecond}',
      'publishedAt': DateTime.now().toIso8601String(),
      'author': _authorController.text,
      'category': _selectedCategory,
      'views': 0,
      'likes': 0,
      'comments': 0,
      'relatedTeams': _selectedTeams,
      'relatedPlayers': _selectedPlayers,
    };

    await DataService().createNews(newNews);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('News created successfully!')),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null || !user.isEditor) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Text('You don\'t have permission to create news.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create News'),
        actions: [
          IconButton(icon: const Icon(Icons.preview), onPressed: _previewNews),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: _categories
                  .map(
                    (cat) => ButtonSegment(
                      value: cat,
                      label: Text(cat.toUpperCase()),
                    ),
                  )
                  .toList(),
              selected: {_selectedCategory},
              onSelectionChanged: (Set<String> selection) {
                setState(() {
                  _selectedCategory = selection.first;
                });
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Enter title' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'Content',
                border: OutlineInputBorder(),
              ),
              maxLines: 10,
              validator: (v) => v!.isEmpty ? 'Enter content' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: TextEditingController(text: _selectedImageUrl),
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _selectedImageUrl = v,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Related Teams',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableTeams
                  .map(
                    (team) => FilterChip(
                      label: Text(team.toUpperCase()),
                      selected: _selectedTeams.contains(team),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTeams.add(team);
                          } else {
                            _selectedTeams.remove(team);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),

            const Text(
              'Related Players',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availablePlayers
                  .map(
                    (player) => FilterChip(
                      label: Text(player),
                      selected: _selectedPlayers.contains(player),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedPlayers.add(player);
                          } else {
                            _selectedPlayers.remove(player);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _submitNews,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('PUBLISH NEWS'),
            ),
          ],
        ),
      ),
    );
  }

  void _previewNews() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preview'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _titleController.text,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_contentController.text),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: _selectedTeams
                    .map((t) => Chip(label: Text(t)))
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
