import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/radio_station.dart';

class StationCard extends StatelessWidget {
  final RadioStation station;
  final bool isCurrentStation;
  final bool isPlaying;
  final bool isLoading;
  final VoidCallback onTap;

  const StationCard({
    super.key,
    required this.station,
    required this.isCurrentStation,
    required this.isPlaying,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrentStation
              ? const Color(0xFF6C63FF).withOpacity(0.12)
              : const Color(0xFF141428),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrentStation
                ? const Color(0xFF6C63FF).withOpacity(0.5)
                : Colors.white.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            _Logo(url: station.logoUrl),
            const SizedBox(width: 12),
            Expanded(child: _Info(station: station, isPlaying: isCurrentStation && isPlaying)),
            const SizedBox(width: 8),
            _PlayButton(
              isLoading: isCurrentStation && isLoading,
              isPlaying: isCurrentStation && isPlaying,
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final String url;
  const _Logo({required this.url});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              placeholder: (_, __) => _placeholder(),
              errorWidget: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        width: 52,
        height: 52,
        color: const Color(0xFF1E1E38),
        child: const Icon(Icons.radio, color: Color(0xFF6C63FF), size: 26),
      );
}

class _Info extends StatelessWidget {
  final RadioStation station;
  final bool isPlaying;
  const _Info({required this.station, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          station.name,
          style: TextStyle(
            color: isPlaying ? Colors.white : Colors.white70,
            fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (station.genre.isNotEmpty)
              _Pill(station.genre, const Color(0xFF6C63FF)),
            if (station.countryCode.isNotEmpty) ...[
              const SizedBox(width: 5),
              Text(station.countryCode,
                  style: const TextStyle(color: Colors.white30, fontSize: 11)),
            ],
            if (station.bitrate > 0) ...[
              const SizedBox(width: 5),
              Text('${station.bitrate}k',
                  style: const TextStyle(color: Colors.white20, fontSize: 10)),
            ],
          ],
        ),
        if (isPlaying) ...[
          const SizedBox(height: 4),
          const _WaveRow(),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
      );
}

class _PlayButton extends StatelessWidget {
  final bool isLoading;
  final bool isPlaying;
  const _PlayButton({required this.isLoading, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 36,
        height: 36,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Color(0xFF6C63FF),
        ),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: isPlaying
            ? const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3BC9DB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPlaying ? null : const Color(0xFF1E1E38),
        shape: BoxShape.circle,
      ),
      child: Icon(
        isPlaying ? Icons.pause : Icons.play_arrow,
        color: Colors.white,
        size: 20,
      ),
    );
  }
}

class _WaveRow extends StatefulWidget {
  const _WaveRow();

  @override
  State<_WaveRow> createState() => _WaveRowState();
}

class _WaveRowState extends State<_WaveRow> with TickerProviderStateMixin {
  late List<AnimationController> _ctrl;
  late List<Animation<double>> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = List.generate(
      5,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 350 + i * 70),
      )..repeat(reverse: true),
    );
    _anim = _ctrl
        .map((c) => Tween<double>(begin: 2, end: 10)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _ctrl) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('LIVE  ',
            style: TextStyle(
              color: Color(0xFF6C63FF),
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            )),
        ...List.generate(5, (i) => AnimatedBuilder(
              animation: _anim[i],
              builder: (_, __) => Container(
                width: 2.5,
                height: _anim[i].value,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFF3BC9DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            )),
      ],
    );
  }
}
