import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/radio_provider.dart';

class RadioSearchBar extends StatelessWidget {
  final TextEditingController controller;

  const RadioSearchBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          onChanged: (q) => context.read<RadioProvider>().searchStations(q),
          onSubmitted: (q) => context.read<RadioProvider>().searchStations(q),
          decoration: InputDecoration(
            hintText: 'Search stations, genres...',
            hintStyle: const TextStyle(color: Colors.white30),
            prefixIcon: const Icon(Icons.search, color: Colors.white30, size: 20),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white30, size: 18),
                    onPressed: () {
                      controller.clear();
                      context.read<RadioProvider>().fetchTopStations();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ),
    );
  }
}
