import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

class MediaViewerScreen extends StatefulWidget {
  final List<String> mediaUrls;
  final int initialIndex;
  final String heroTag;

  const MediaViewerScreen({
    super.key,
    required this.mediaUrls,
    required this.initialIndex,
    required this.heroTag,
  });

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;
  final TransformationController _transformController = TransformationController();
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.mediaUrls.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.mediaUrls.length - 1).toInt();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    setState(() {
      if (_isZoomed) {
        _transformController.value = Matrix4.identity();
      } else {
        _transformController.value = Matrix4.identity()..scale(2.5);
      }
      _isZoomed = !_isZoomed;
    });
  }

  void _handlePageChanged(int index) {
    _transformController.value = Matrix4.identity();
    setState(() {
      _currentIndex = index;
      _isZoomed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (widget.mediaUrls.isEmpty)
            const Center(
              child: Text('No media available', style: TextStyle(color: Colors.white70)),
            )
          else
            PageView.builder(
              controller: _pageController,
              onPageChanged: _handlePageChanged,
              itemCount: widget.mediaUrls.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onDoubleTap: _toggleZoom,
                  onVerticalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity > 500) Navigator.maybePop(context);
                  },
                  child: InteractiveViewer(
                    transformationController: _transformController,
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Hero(
                      tag: '${widget.heroTag}_$index',
                      child: Image.network(
                        widget.mediaUrls[index],
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          if (reduceMotion) {
                            return const Center(
                              child: Icon(Icons.image_outlined,
                                  color: Colors.white70, size: 30),
                            );
                          }
                          return const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white70,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade900,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                            size: 64,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Close media viewer',
                    onPressed: () => Navigator.maybePop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.48),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.square(48),
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  if (widget.mediaUrls.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.50),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${widget.mediaUrls.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
