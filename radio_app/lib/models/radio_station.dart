class RadioStation {
  final String id; // stationuuid from API
  final String name;
  final String streamUrl;
  final String resolvedUrl; // url_resolved - pre-resolved stream URL
  final String logoUrl;
  final String tags;
  final String countryCode;
  final String language;
  final int votes;
  final int bitrate;
  final String codec;
  final bool lastCheckOk;

  const RadioStation({
    required this.id,
    required this.name,
    required this.streamUrl,
    this.resolvedUrl = '',
    this.logoUrl = '',
    this.tags = '',
    this.countryCode = '',
    this.language = '',
    this.votes = 0,
    this.bitrate = 0,
    this.codec = '',
    this.lastCheckOk = true,
  });

  String get playbackUrl =>
      resolvedUrl.isNotEmpty ? resolvedUrl : streamUrl;

  String get genre {
    if (tags.isEmpty) return 'Radio';
    final parts = tags.split(',');
    final first = parts.first.trim();
    return first.isNotEmpty ? first[0].toUpperCase() + first.substring(1) : 'Radio';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'streamUrl': streamUrl,
        'resolvedUrl': resolvedUrl,
        'logoUrl': logoUrl,
        'tags': tags,
        'countryCode': countryCode,
        'language': language,
        'votes': votes,
        'bitrate': bitrate,
        'codec': codec,
        'lastCheckOk': lastCheckOk,
      };

  factory RadioStation.fromJson(Map<String, dynamic> json) => RadioStation(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        streamUrl: json['streamUrl'] as String? ?? '',
        resolvedUrl: json['resolvedUrl'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? '',
        tags: json['tags'] as String? ?? '',
        countryCode: json['countryCode'] as String? ?? '',
        language: json['language'] as String? ?? '',
        votes: json['votes'] as int? ?? 0,
        bitrate: json['bitrate'] as int? ?? 0,
        codec: json['codec'] as String? ?? '',
        lastCheckOk: json['lastCheckOk'] as bool? ?? true,
      );

  factory RadioStation.fromApiJson(Map<String, dynamic> json) => RadioStation(
        id: json['stationuuid'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown Station',
        streamUrl: json['url'] as String? ?? '',
        resolvedUrl: json['url_resolved'] as String? ?? '',
        logoUrl: json['favicon'] as String? ?? '',
        tags: json['tags'] as String? ?? '',
        countryCode: json['countrycode'] as String? ?? '',
        language: json['language'] as String? ?? '',
        votes: json['votes'] as int? ?? 0,
        bitrate: json['bitrate'] as int? ?? 0,
        codec: json['codec'] as String? ?? '',
        lastCheckOk: (json['lastcheckok'] as int? ?? 1) == 1,
      );
}
