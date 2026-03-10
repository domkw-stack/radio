import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/radio_station.dart';

class RadioAudioHandler extends BaseAudioHandler with SeekHandler {
  final _player = AudioPlayer();
  RadioStation? _currentStation;

  RadioAudioHandler() {
    _player.playbackEventStream.listen(_broadcastState);
    _player.playerStateStream.listen((_) {
      _broadcastState(_player.playbackEvent);
    });
  }

  RadioStation? get currentStation => _currentStation;

  Future<void> playStation(RadioStation station) async {
    _currentStation = station;
    mediaItem.add(MediaItem(
      id: station.playbackUrl,
      title: station.name,
      artist: station.genre,
      album: '${station.countryCode} • ${station.bitrate > 0 ? "${station.bitrate}kbps" : ""}',
      artUri: station.logoUrl.isNotEmpty ? Uri.parse(station.logoUrl) : null,
      extras: {
        'stationId': station.id,
        'stationName': station.name,
        'logoUrl': station.logoUrl,
      },
    ));
    try {
      await _player.setUrl(station.playbackUrl);
      await _player.play();
    } catch (_) {}
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {MediaAction.play, MediaAction.pause, MediaAction.stop},
      androidCompactActionIndices: const [0],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
    ));
  }

  @override
  Future<void> onTaskRemoved() async => stop();
}
