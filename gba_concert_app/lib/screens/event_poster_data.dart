/// The event and ticket information printed on a shareable poster.
class EventPosterData {
  final String artist;
  final String subtitle;
  final String venue;
  final String dateText;
  final String price;
  final int seed;

  const EventPosterData({
    required this.artist,
    required this.subtitle,
    required this.venue,
    required this.dateText,
    required this.price,
    required this.seed,
  });

  // The design preview uses the example price and dates in the supplied sketch.
  static const preview = EventPosterData(
    artist: '周杰伦',
    subtitle: '嘉年华世界巡回演唱会',
    venue: '香港 · 启德体育园主场馆',
    dateText: '2026.12.08–2026.12.27',
    price: '597',
    seed: 0,
  );

  String get qrPayload => [
        [artist, subtitle].where((part) => part.isNotEmpty).join(' '),
        venue,
        dateText,
        if (price.isNotEmpty) '¥$price 起',
      ].join('\n');
}
