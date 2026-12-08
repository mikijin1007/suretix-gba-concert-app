import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/poster_export.dart';
import '../widgets/poster_qr.dart';
import 'event_poster_data.dart';

/// The ticket itself is the export boundary; the navigation and save control
/// belong to the viewer and are never baked into the shared image.
class EventPosterScreen extends StatefulWidget {
  const EventPosterScreen({super.key, required this.data});

  final EventPosterData data;

  @override
  State<EventPosterScreen> createState() => _EventPosterScreenState();
}

class _EventPosterScreenState extends State<EventPosterScreen> {
  final _posterKey = GlobalKey();
  bool _saving = false;
  bool _imagesReady = false;

  String get _cover {
    final event = widget.data;
    if (event.artist.contains('周杰伦') &&
        (event.subtitle.contains('嘉年华') || event.artist.contains('嘉年华'))) {
      return 'assets/images/share_carnival.jpg';
    }
    final index = event.seed % 9 + 1;
    return 'assets/images/concert_${index == 9 ? 10 : index}.jpg';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await Future.wait([
        precacheImage(AssetImage(_cover), context),
        precacheImage(
            const AssetImage('assets/images/logo_white.png'), context),
      ]);
      if (mounted) setState(() => _imagesReady = true);
    });
  }

  Future<void> _save() async {
    if (_saving || !_imagesReady) return;
    setState(() => _saving = true);
    try {
      await savePosterPng(
          context, _posterKey, '稳飞-${widget.data.artist}-演出海报.png');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('海报保存失败，请重试')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: DefaultTextStyle(
          style:
              const TextStyle(fontFamily: 'SureTixPoster', color: Colors.white),
          child: Column(
            children: [
              SizedBox(
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text('分享海报',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: IconButton(
                          tooltip: '返回',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(LucideIcons.chevronLeft, size: 22),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(builder: (context, constraints) {
                  final width = math.min(354.0, constraints.maxWidth - 36);
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: RepaintBoundary(
                            key: _posterKey,
                            child: SizedBox(
                              width: width,
                              child: _Ticket(data: widget.data, cover: _cover),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 354),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: _imagesReady && !_saving ? _save : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.amber,
                        foregroundColor: AppColors.amberInk,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        textStyle: const TextStyle(
                            fontFamily: 'SureTixPoster',
                            fontWeight: FontWeight.w700,
                            fontSize: 15),
                      ),
                      icon: Icon(
                          _saving ? LucideIcons.clock : LucideIcons.download,
                          size: 17),
                      label: Text(_saving ? '正在生成海报' : '保存海报'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _stock = Color(0xFF201C21);
const _stubHeight = 91.0;

class _Ticket extends StatelessWidget {
  const _Ticket({required this.data, required this.cover});
  final EventPosterData data;
  final String cover;

  @override
  Widget build(BuildContext context) {
    final title = [data.artist, data.subtitle]
        .where((s) => s.trim().isNotEmpty)
        .join(' · ');
    return ClipPath(
      clipper: const _TicketClipper(),
      child: ColoredBox(
        color: _stock,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CoverStage(asset: cover, name: title),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 7, 19, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(LucideIcons.mapPin,
                        color: AppColors.amberBright, size: 13),
                    const SizedBox(width: 5),
                    Expanded(
                        child: Text(data.venue,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFFD8CCD1)))),
                  ]),
                  const SizedBox(height: 6),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: Color(0xFFFFF9F6))),
                  const SizedBox(height: 13),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Flexible(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: data.price.isEmpty
                              ? const Text('票价待定',
                                  style: TextStyle(
                                      fontSize: 17,
                                      color: AppColors.amberBright))
                              : Text.rich(
                                  TextSpan(children: [
                                    const TextSpan(
                                        text: '¥',
                                        style: TextStyle(fontSize: 19)),
                                    TextSpan(
                                        text: data.price,
                                        style: const TextStyle(
                                            fontSize: 41, letterSpacing: -1.3)),
                                    const TextSpan(
                                        text: ' 起',
                                        style: TextStyle(
                                            fontSize: 12, letterSpacing: 0)),
                                  ]),
                                  style: const TextStyle(
                                      fontFamily: 'SureTixPoster',
                                      height: 1.12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.amberBright),
                                )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(data.dateText,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                color: Color(0xFFE4DCE0),
                                fontFeatures: [
                                  ui.FontFeature.tabularFigures()
                                ])),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            SizedBox(
                height: _stubHeight,
                child: CustomPaint(
                  foregroundPainter: const _Perforation(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 19),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset('assets/images/logo_white.png',
                              width: 113,
                              filterQuality: FilterQuality.high,
                              semanticLabel: '稳飞 SureTix'),
                          const SizedBox(height: 8),
                          const Text('稳飞稳出票  没单无票必退一赔一',
                              style: TextStyle(
                                  fontSize: 10,
                                  height: 1.35,
                                  color: Color(0xFFE1D5DA))),
                        ],
                      )),
                      const SizedBox(width: 8),
                      PosterQr(data: data.qrPayload, size: 67),
                    ]),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _CoverStage extends StatelessWidget {
  const _CoverStage({required this.asset, required this.name});
  final String asset;
  final String name;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, constraints) {
      final coverWidth = constraints.maxWidth * .715;
      return SizedBox(
        height: coverWidth * 1.5 + 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
                child: ClipRect(
                    child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                  sigmaX: 24, sigmaY: 24, tileMode: TileMode.clamp),
              child: ExcludeSemantics(
                  child: Image.asset(asset, fit: BoxFit.cover)),
            ))),
            const Positioned.fill(
                child: DecoratedBox(
                    decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xA038162B), Color(0xAA2A1222), _stock],
                stops: [0, .68, 1],
              ),
            ))),
            Container(
              width: coverWidth,
              height: coverWidth * 1.5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x71040003),
                      blurRadius: 16,
                      offset: Offset(0, 7))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset(asset,
                    fit: BoxFit.cover,
                    semanticLabel: '$name 演出封面',
                    filterQuality: FilterQuality.high),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper();
  @override
  Path getClip(Size size) {
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(19),
      ));
    final seam = size.height - _stubHeight;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, seam), radius: 6))
      ..addOval(Rect.fromCircle(center: Offset(size.width, seam), radius: 6));
    return Path.combine(PathOperation.difference, outline, notches);
  }

  @override
  bool shouldReclip(_TicketClipper oldClipper) => false;
}

class _Perforation extends CustomPainter {
  const _Perforation();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF66545F)
      ..strokeWidth = 1;
    for (double x = 10; x < size.width - 10; x += 7) {
      canvas.drawLine(
          Offset(x, .5), Offset(math.min(x + 3.5, size.width - 10), .5), paint);
    }
  }

  @override
  bool shouldRepaint(_Perforation oldDelegate) => false;
}
