import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'CS:GO Portal';

  static const Map<String, Color> teamColors = {
    'NaVi': Color(0xFFFEDD2F),
    'G2': Color(0xFF1A2A3A),
    'Vitality': Color(0xFFFFD100),
    'FaZe': Color(0xFF8B1E3F),
  };

  static const List<String> maps = [
    'Mirage',
    'Inferno',
    'Nuke',
    'Overpass',
    'Ancient',
    'Vertigo',
    'Anubis',
  ];

  static const Map<String, Color> matchStatusColors = {
    'live': Color(0xFFFF4D5A),
    'upcoming': Color(0xFF2196F3),
    'finished': Color(0xFF4CAF50),
  };

  static const List<Map<String, dynamic>> bottomNavItems = [
    {'icon': Icons.home, 'label': 'Home'},
    {'icon': Icons.article, 'label': 'News'},
    {'icon': Icons.sports_esports, 'label': 'Matches'},
    {'icon': Icons.people, 'label': 'Teams'},
  ];
}
