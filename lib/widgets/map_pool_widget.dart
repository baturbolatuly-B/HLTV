import 'package:flutter/material.dart';
import '../core/constants.dart';

class MapPoolWidget extends StatelessWidget {
  final List<String>? pickedMaps;
  final List<String>? bannedMaps;

  const MapPoolWidget({super.key, this.pickedMaps, this.bannedMaps});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MAP POOL',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppConstants.maps.map((map) {
            final isPicked = pickedMaps?.contains(map) ?? false;
            final isBanned = bannedMaps?.contains(map) ?? false;
            return Container(
              width: 70,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isPicked
                    ? Colors.green.withOpacity(0.1)
                    : isBanned
                    ? Colors.red.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isPicked
                      ? Colors.green
                      : isBanned
                      ? Colors.red
                      : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    map.substring(0, 3).toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  if (isPicked)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                  if (isBanned)
                    const Icon(Icons.cancel, color: Colors.red, size: 16),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
