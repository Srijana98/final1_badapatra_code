
// code for the smooth scrolling
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class TopNewsBar extends StatefulWidget {
  final List<dynamic> notices;

  const TopNewsBar({
    Key? key,
    required this.notices,
  }) : super(key: key);

  @override
  State<TopNewsBar> createState() => _TopNewsBarState();
}

class _TopNewsBarState extends State<TopNewsBar>
    with SingleTickerProviderStateMixin {
  final ScrollController _hController = ScrollController();
  bool _isUserInteracting = false;
  final double _scrollPixelsPerSecond = 20.0;
  Ticker? _ticker;
  double _lastTickTime = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ticker!.start();
    });
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _hController.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_isUserInteracting) return;
    if (!_hController.hasClients) return;

    final double maxScroll = _hController.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final double currentTime = elapsed.inMicroseconds / 1000000.0;
    final double delta = currentTime - _lastTickTime;
    _lastTickTime = currentTime;

    // Clamp delta to avoid huge jumps after pause/resume
    final double safeDelta = delta.clamp(0.0, 0.05);

    double newOffset = _hController.offset + (_scrollPixelsPerSecond * safeDelta);

    // Seamless loop
    if (newOffset >= maxScroll) {
      newOffset = newOffset - maxScroll;
    }

    _hController.jumpTo(newOffset);
  }

  void _pauseAutoScroll() {
    if (!_isUserInteracting) {
      _isUserInteracting = true;
    }
  }

  void _resumeAutoScroll() {
    if (_isUserInteracting) {
      _lastTickTime = 0; // Reset delta to avoid position jump on resume
      _isUserInteracting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.notices.isEmpty) {
      return const SizedBox.shrink();
    }

    final allNotices = widget.notices
        .map((n) => _stripHtmlTags(n['notices'] ?? ''))
        .join('   ||   ');

    return Container(
      height: 35,
      color: const Color(0xFF233072),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            color: Colors.red.shade700,
            alignment: Alignment.center,
            child: const Text(
              'सूचनाहरू(**):',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: Listener(
              onPointerDown: (_) => _pauseAutoScroll(),
              onPointerUp: (_) => _resumeAutoScroll(),
              onPointerCancel: (_) => _resumeAutoScroll(),
              child: MouseRegion(
                onEnter: (_) => _pauseAutoScroll(),
                onExit: (_) => _resumeAutoScroll(),
                child: SingleChildScrollView(
                  controller: _hController,
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      "$allNotices   ||   $allNotices   ||   $allNotices",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _stripHtmlTags(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}