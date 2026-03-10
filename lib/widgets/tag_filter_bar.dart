import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/radio_provider.dart';

class TagFilterBar extends StatelessWidget {
  const TagFilterBar({super.key});

  static const _defaultTags = [
    'pop', 'rock', 'jazz', 'news', 'classical',
    'electronic', 'hiphop', 'country', 'arabic', 'ambient',
    'dance', 'talk', 'sports', 'chillout', 'oldies',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<RadioProvider>(
      builder: (context, provider, _) {
        final tags = provider.tags.isNotEmpty ? provider.tags : _defaultTags;
        return SizedBox(
          height: 38,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            children: [
              // "Top" chip
              _TagChip(
                label: '🔥 Top',
                isSelected: provider.activeFilter == StationsFilter.top,
                onTap: provider.fetchTopStations,
              ),
              ...tags.map((tag) => _TagChip(
                    label: tag,
                    isSelected: provider.selectedTag == tag,
                    onTap: () => provider.filterByTag(tag),
                  )),
            ],
          ),
        );
      },
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TagChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF3BC9DB)],
                )
              : null,
          color: isSelected ? null : const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
