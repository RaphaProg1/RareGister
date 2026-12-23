import 'package:raregister/l10n/languages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/utils/error_messages.dart';
import '../../../core/widgets/feed_home_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../posts/data/post_providers.dart';
import '../../posts/domain/post.dart';

final mapPostsProvider = FutureProvider<List<CarPost>>((ref) {
  return ref.watch(postRepositoryProvider).explore();
});

class SightingsMapScreen extends ConsumerStatefulWidget {
  const SightingsMapScreen({super.key});

  @override
  ConsumerState<SightingsMapScreen> createState() => _SightingsMapScreenState();
}

class _SightingsMapScreenState extends ConsumerState<SightingsMapScreen> {
  final _controller = MapController();
  LatLng _center = const LatLng(-23.5505, -46.6333);
  String? _permissionMessage;

  Future<void> _centerOnUser() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(
        () => _permissionMessage =
            'Permissão negada. O mapa continua mostrando avistamentos aproximados.',
      );
      return;
    }
    final position = await Geolocator.getCurrentPosition();
    final point = LatLng(position.latitude, position.longitude);
    setState(() => _center = point);
    _controller.move(point, 12);
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(mapPostsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de avistamentos'),
        actions: const [FeedHomeButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _centerOnUser,
        child: const Icon(Icons.my_location_rounded),
      ),
      body: Column(
        children: [
          if (_permissionMessage != null)
            MaterialBanner(
              content: Text(_permissionMessage!),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _permissionMessage = null),
                  child: const Text('OK'),
                ),
              ],
            ),
          Expanded(
            child: posts.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorState(
                message:
                    'Não foi possível carregar o mapa.\n${friendlyError(error)}',
                onRetry: () => ref.invalidate(mapPostsProvider),
              ),
              data: (items) {
                final located = items
                    .where(
                      (post) => post.latitude != null && post.longitude != null,
                    )
                    .toList();
                return FlutterMap(
                  mapController: _controller,
                  options: MapOptions(initialCenter: _center, initialZoom: 5),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.onvyk.raregister',
                    ),
                    MarkerLayer(
                      markers: located.map((post) {
                        return Marker(
                          width: 48,
                          height: 48,
                          point: LatLng(post.latitude!, post.longitude!),
                          child: IconButton.filled(
                            tooltip: post.title,
                            onPressed: () => _showPreview(context, post),
                            icon: const Icon(
                              Icons.directions_car_filled_rounded,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPreview(BuildContext context, CarPost post) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ListTile(
        title: Text(post.title),
        subtitle: Text(context.l10n.approxLocation),
        trailing: const Icon(Icons.arrow_forward_rounded),
        onTap: () {
          Navigator.of(context).pop();
          context.push('/posts/${post.id}');
        },
      ),
    );
  }
}
