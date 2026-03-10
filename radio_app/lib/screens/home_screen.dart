import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/radio_provider.dart';
import '../widgets/now_playing_bar.dart';
import '../widgets/station_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/tag_filter_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A18),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            RadioSearchBar(controller: _searchController),
            const TagFilterBar(),
            Expanded(child: _buildBody(context)),
            const NowPlayingBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3BC9DB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.radio, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Radio Live',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Consumer<RadioProvider>(
                  builder: (_, p, __) => Text(
                    '${p.stations.length} stations',
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          // Country filter button
          _CountryButton(),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Consumer<RadioProvider>(
      builder: (context, provider, _) {
        if (provider.stationsLoading) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF6C63FF)),
                SizedBox(height: 16),
                Text('Loading stations...', style: TextStyle(color: Colors.white54)),
              ],
            ),
          );
        }

        if (provider.stationsError != null && provider.stations.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, color: Colors.white30, size: 56),
                const SizedBox(height: 16),
                Text(
                  provider.stationsError!,
                  style: const TextStyle(color: Colors.white54, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: provider.fetchTopStations,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        if (provider.stations.isEmpty) {
          return const Center(
            child: Text('No stations found', style: TextStyle(color: Colors.white38)),
          );
        }

        return RefreshIndicator(
          color: const Color(0xFF6C63FF),
          backgroundColor: const Color(0xFF1A1A2E),
          onRefresh: provider.fetchTopStations,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            itemCount: provider.stations.length,
            itemBuilder: (context, index) {
              final station = provider.stations[index];
              final isCurrent = provider.currentStation?.id == station.id;
              return StationCard(
                station: station,
                isCurrentStation: isCurrent,
                isPlaying: isCurrent && provider.isPlaying,
                isLoading: isCurrent && provider.isLoading,
                onTap: () => provider.playStation(station),
              );
            },
          ),
        );
      },
    );
  }
}

class _CountryButton extends StatelessWidget {
  final List<Map<String, String>> _countries = const [
    {'code': '', 'name': 'All Countries', 'flag': '🌍'},
    {'code': 'SA', 'name': 'Saudi Arabia', 'flag': '🇸🇦'},
    {'code': 'EG', 'name': 'Egypt', 'flag': '🇪🇬'},
    {'code': 'AE', 'name': 'UAE', 'flag': '🇦🇪'},
    {'code': 'US', 'name': 'USA', 'flag': '🇺🇸'},
    {'code': 'GB', 'name': 'UK', 'flag': '🇬🇧'},
    {'code': 'DE', 'name': 'Germany', 'flag': '🇩🇪'},
    {'code': 'FR', 'name': 'France', 'flag': '🇫🇷'},
    {'code': 'TR', 'name': 'Turkey', 'flag': '🇹🇷'},
    {'code': 'MA', 'name': 'Morocco', 'flag': '🇲🇦'},
    {'code': 'IQ', 'name': 'Iraq', 'flag': '🇮🇶'},
  ];

  const _CountryButton();

  @override
  Widget build(BuildContext context) {
    return Consumer<RadioProvider>(
      builder: (context, provider, _) {
        return GestureDetector(
          onTap: () => _showCountryPicker(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: provider.selectedCountry.isNotEmpty
                  ? const Color(0xFF6C63FF).withOpacity(0.2)
                  : const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: provider.selectedCountry.isNotEmpty
                    ? const Color(0xFF6C63FF)
                    : Colors.white12,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.public, color: Colors.white54, size: 16),
                const SizedBox(width: 4),
                Text(
                  provider.selectedCountry.isEmpty
                      ? 'Country'
                      : provider.selectedCountry,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCountryPicker(BuildContext context, RadioProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Country',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._countries.map((c) => ListTile(
                  leading: Text(c['flag']!, style: const TextStyle(fontSize: 24)),
                  title: Text(c['name']!, style: const TextStyle(color: Colors.white)),
                  trailing: provider.selectedCountry == c['code']
                      ? const Icon(Icons.check_circle, color: Color(0xFF6C63FF))
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    if (c['code']!.isEmpty) {
                      provider.fetchTopStations();
                    } else {
                      provider.filterByCountry(c['code']!);
                    }
                  },
                )),
          ],
        ),
      ),
    );
  }
}
