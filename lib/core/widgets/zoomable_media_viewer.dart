import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../features/posts/domain/post.dart';
import 'raregister_video_player.dart';

class ZoomableMediaViewer extends StatefulWidget {
  const ZoomableMediaViewer({
    super.key,
    required this.items,
    this.initialIndex = 0,
  });

  final List<PostImage> items;
  final int initialIndex;

  static Future<void> open(
    BuildContext context, {
    required List<PostImage> items,
    int initialIndex = 0,
  }) {
    if (items.isEmpty) return Future.value();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => ZoomableMediaViewer(
          items: items,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  State<ZoomableMediaViewer> createState() => _ZoomableMediaViewerState();
}

class _ZoomableMediaViewerState extends State<ZoomableMediaViewer> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1}/${widget.items.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.items.length,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, index) {
          final item = widget.items[index];
          if (item.isVideo) {
            return RareGisterVideoPlayer(
              url: item.url,
              fit: BoxFit.contain,
              autoPlay: true,
            );
          }
          return InteractiveViewer(
            minScale: 1,
            maxScale: 4.5,
            child: Center(
              child: CachedNetworkImage(
                imageUrl: item.url,
                fit: BoxFit.contain,
                placeholder: (_, __) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
