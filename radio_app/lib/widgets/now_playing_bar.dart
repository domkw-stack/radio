import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/radio_provider.dart';

class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RadioProvider>();
    final station = provider.currentStation;
    if (station == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5A53E0), Color(0xFF2E2E5E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Logo
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: station.logoUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: station.logoUrl,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _defaultLogo(),
                  )
                : _defaultLogo(),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station.name,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      station.genre,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    if (station.countryCode.isNotEmpty) ...[
                      const Text(' • ', style: TextStyle(color: Colors.white24, fontSize: 12)),
                      Text(
                        station.countryCode,
                        style: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                    if (station.bitrate > 0) ...[
                      const Text(' • ', style: TextStyle(color: Colors.white24, fontSize: 12)),
                      Text(
                        '${station.bitrate}kbps',
                        style: const TextStyle(color: Colors.white24, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Stop
          GestureDetector(
            onTap: provider.stop,
            child: const Icon(Icons.stop_circle_outlined, color: Colors.white54, size: 32),
          ),
          const SizedBox(width: 8),

          // Play/Pause
          GestureDetector(
            onTap: provider.togglePlayPause,
            child: provider.isLoading
                ? const SizedBox(
                    width: 42,
                    height: 42,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Icon(
                    provider.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    color: Colors.white,
                    size: 42,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _defaultLogo() => Container(
        width: 46,
        height: 46,
        color: Colors.white10,
        child: const Icon(Icons.radio, color: Colors.white38),
      );
}
