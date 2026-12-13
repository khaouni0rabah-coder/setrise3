import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';
import '../models/map_story_model.dart';
import '../models/hotspot_model.dart';
import '../models/place_model.dart';
import '../models/challenge_model.dart';
import '../models/event_model.dart';
import '../models/digital_soul_model.dart';
import '../data/mock_map_stories.dart';
import '../data/mock_hotspots.dart';
import '../data/mock_places.dart';
import '../data/mock_challenges.dart';
import '../data/mock_events.dart';
import '../data/mock_media_locations.dart';
import '../data/mock_souls.dart';
import '../data/mock_serendipity.dart';
import '../widgets/map_marker.dart';
import '../widgets/place_info_sheet.dart';
import '../widgets/story_cluster.dart';
import '../widgets/quick_filter_chips.dart';
import '../widgets/live_pulse_marker.dart';
import '../widgets/digital_soul_marker.dart';
import '../widgets/hotspot_pulse.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/serendipity_card.dart';
import '../controllers/map_controller.dart';
import '../controllers/story_map_controller.dart';
import '../controllers/challenge_controller.dart';
import '../controllers/hotspot_controller.dart';
import '../controllers/event_controller.dart';
import '../services/location_service.dart';
import 'serendipity_sheet.dart';
import 'xp_badges_screen.dart';
import 'story_viewer_screen.dart';
import 'challenge_detail_screen.dart';
import 'event_detail_screen.dart';
import 'place_profile_screen.dart';
import 'media_player_screen.dart';
import 'live_viewer_screen.dart';
import 'map_search_screen.dart';
import 'map_filter_screen.dart';
import 'create_event_screen.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  // Controllers
  final MapController _mapController = MapController();
  final StoryMapController _storyController = StoryMapController();
  final ChallengeController _challengeController = ChallengeController();
  final HotspotController _hotspotController = HotspotController();
  final EventController _eventController = EventController();

  // Map
  final LocationService _locationService = LocationService();
  final fm.MapController _osmMapCtrl = fm.MapController();
  List<fm.Marker> _markers = [];

  // Data
  List<MapStoryModel> _stories = [];
  List<HotspotModel> _hotspots = [];
  List<PlaceModel> _places = [];
  List<ChallengeModel> _challenges = [];
  List<EventModel> _events = [];
  List<MediaLocation> _mediaLocations = [];

  // Filters
  Map<String, bool> _filters = {
    'stories': true,
    'live': true,
    'videos': true,
    'restaurants': true,
    'shops': true,
    'challenges': true,
    'events': true,
    'hotspots': true,
  };

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _osmMapCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    // التحميل عبر الـ controllers (خدمات وهمية)
    await Future.wait([
      _storyController.load(),
      _challengeController.load(),
      _hotspotController.load(),
      _eventController.load(),
    ]);
    if (!mounted) return;
    _stories = _storyController.stories;
    _hotspots = _hotspotController.hotspots;
    _places = mockPlaces;
    _challenges = _challengeController.challenges.where((c) => c.isActive).toList();
    _events = _eventController.events;
    _mediaLocations = mockMediaLocations;

    _buildAllMarkers();

    setState(() => _isLoading = false);
  }

  void _buildAllMarkers() {
    final markers = <fm.Marker>[];

    // Stories
    if (_filters['stories'] == true) {
      for (final story in _stories) {
        markers.add(MapMarker.buildStoryMarker(story, () {
          _showStoryViewer(story);
        }));
      }
    }

    // Live streams
    if (_filters['live'] == true) {
      for (final story in _stories.where((s) => s.isLive)) {
        markers.add(fm.Marker(
          key: ValueKey('live_${story.id}'),
          point: LatLng(story.lat, story.lng),
          width: 40,
          height: 40,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () => _showLiveViewer(story.locationName, story.userName),
            child: const Icon(Icons.location_on, color: Colors.red, size: 36),
          ),
        ));
      }
    }

    // Media (Videos/Photos)
    if (_filters['videos'] == true) {
      for (final media in _mediaLocations) {
        markers.add(fm.Marker(
          key: ValueKey('media_${media.id}'),
          point: LatLng(media.lat, media.lng),
          width: 40,
          height: 40,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () => _showMediaPlayer(media.mediaUrl, media.description),
            child: const Icon(Icons.location_on, color: Colors.deepPurple, size: 36),
          ),
        ));
      }
    }

    // Hotspots
    if (_filters['hotspots'] == true) {
      for (final hotspot in _hotspots) {
        markers.add(MapMarker.buildHotspotMarker(hotspot, () {
          _showHotspotInfo(hotspot);
        }));
      }
    }

    // Places (Restaurants & Shops)
    if (_filters['restaurants'] == true || _filters['shops'] == true) {
      for (final place in _places) {
        bool show = false;
        if (place.type == 'مطعم' && _filters['restaurants'] == true) show = true;
        if (place.type == 'متجر' && _filters['shops'] == true) show = true;
        if (show) {
          markers.add(MapMarker.buildPlaceMarker(place, () {
            _showPlaceInfo(place);
          }));
        }
      }
    }

    // Challenges
    if (_filters['challenges'] == true) {
      for (final challenge in _challenges) {
        markers.add(MapMarker.buildChallengeMarker(challenge, () {
          _showChallengeDetail(challenge);
        }));
      }
    }

    // Events
    if (_filters['events'] == true) {
      for (final event in _events) {
        markers.add(MapMarker.buildEventMarker(event, () {
          _showEventDetail(event);
        }));
      }
    }

    // أرواح رقمية
    for (final DigitalSoulModel soul in mockSouls) {
      markers.add(fm.Marker(
        key: ValueKey('soul_${soul.userId}'),
        point: LatLng(soul.lat, soul.lng),
        width: 40,
        height: 40,
        alignment: Alignment.topCenter,
        child: const Icon(Icons.location_on, color: Colors.cyan, size: 36),
      ));
    }

    setState(() => _markers = markers);
  }

  void _toggleFilter(String key, bool value) {
    setState(() {
      _filters[key] = value;
    });
    _buildAllMarkers();
  }

  void _applyFilters(Map<String, bool> newFilters) {
    setState(() {
      _filters = newFilters;
    });
    _buildAllMarkers();
  }

  // ─── Navigation to detail screens ──────────────────────────────────────

  void _showStoryViewer(MapStoryModel story) {
    final index = _stories.indexWhere((s) => s.id == story.id);
    if (index == -1) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoryViewerScreen(
          stories: _stories,
          initialIndex: index,
        ),
      ),
    );
  }

  void _showPlaceInfo(PlaceModel place) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaceProfileScreen(place: place)),
    );
  }

  void _showChallengeDetail(ChallengeModel challenge) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChallengeDetailScreen(challenge: challenge),
      ),
    );
  }

  void _showEventDetail(EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(event: event),
      ),
    );
  }

  void _showMediaPlayer(String mediaUrl, String description) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MediaPlayerScreen(
          mediaUrl: mediaUrl,
          description: description,
        ),
      ),
    );
  }

  void _showLiveViewer(String title, String host) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveViewerScreen(
          streamTitle: title,
          hostName: host,
        ),
      ),
    );
  }

  void _showHotspotInfo(HotspotModel hotspot) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${hotspot.name}: ${hotspot.activityCount} نشاط'),
        backgroundColor: MapColors.accent,
      ),
    );
  }

  void _goToCurrentLocation() async {
    final loc = await _locationService.getCurrentLocation();
    _osmMapCtrl.move(LatLng(loc['lat']!, loc['lng']!), 14);
  }

  void _flyTo(double lat, double lng) {
    _osmMapCtrl.move(LatLng(lat, lng), 16);
  }

  void _showSerendipityList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: MapColors.bg,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(16),
        shrinkWrap: true,
        children: [
          const Text('لقاءات المصادفة ✨',
              style: TextStyle(color: MapColors.text, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          for (final m in mockSerendipity)
            GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => SerendipitySheet(match: m),
                );
              },
              child: SerendipityCard(match: m),
            ),
        ],
      ),
    );
  }

  void _showStoryCluster() {
    if (_stories.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StoryCluster(
        stories: _stories,
        initialStory: _stories.first,
        onStoryTap: (story) {
          Navigator.pop(ctx);
          _showStoryViewer(story);
        },
      ),
    );
  }

  Widget _buildBottomStrip() {
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          GestureDetector(
            onTap: _showStoryCluster,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: MapColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const LivePulseMarker(),
                const SizedBox(width: 8),
                Text('القصص (${_stories.length})', style: const TextStyle(color: MapColors.text, fontSize: 12)),
              ]),
            ),
          ),
          for (final h in _hotspots)
            GestureDetector(
              onTap: () => _flyTo(h.lat, h.lng),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: MapColors.surface, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  HotspotPulse(color: MapColors.orange),
                  const SizedBox(width: 6),
                  Text(h.name, style: const TextStyle(color: MapColors.text, fontSize: 12)),
                ]),
              ),
            ),
          for (final soul in mockSouls)
            GestureDetector(
              onTap: () => _flyTo(soul.lat, soul.lng),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: MapColors.surface, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  DigitalSoulMarker(name: soul.name, mood: soul.mood),
                  const SizedBox(width: 6),
                  Text(soul.name, style: const TextStyle(color: MapColors.text, fontSize: 12)),
                ]),
              ),
            ),
          for (final m in _mediaLocations)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: MediaThumbnail(
                imageEmoji: '🎬',
                onTap: () => _showMediaPlayer(m.mediaUrl, m.description),
              ),
            ),
        ],
      ),
    );
  }

  void _createEvent() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateEventScreen(lat: 36.7538, lng: 3.0588),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MapColors.bg,
      body: Stack(
        children: [
          // ══════════════════════ الخريطة ══════════════════════
          fm.FlutterMap(
            mapController: _osmMapCtrl,
            options: fm.MapOptions(
              initialCenter: const LatLng(36.7538, 3.0588),
              initialZoom: 14,
              onPositionChanged: (camera, hasGesture) =>
                  _mapController.updateZoom(camera.zoom),
            ),
            children: [
              fm.TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.setrise.setrise',
              ),
              fm.MarkerLayer(markers: _markers),
              const fm.RichAttributionWidget(
                alignment: fm.AttributionAlignment.bottomLeft,
                attributions: [
                  fm.TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: MapColors.accent)),

          // ══════════════════════ شريط علوي ══════════════════════
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: MapColors.bg.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'الخريطة',
                      style: TextStyle(color: MapColors.text, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Spacer(),

                  // بحث
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapSearchScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MapColors.bg.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.search, color: MapColors.text, size: 22),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // فلترة
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push<Map<String, bool>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MapFilterScreen(initialFilters: _filters),
                        ),
                      );
                      if (result != null) _applyFilters(result);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: MapColors.bg.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.tune, color: MapColors.text, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ══════════════════════ فلاتر سريعة ══════════════════════
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: QuickFilterChips(
              filters: _filters,
              onToggle: _toggleFilter,
            ),
          ),

          // ══════════════════════ شريط سفلي ══════════════════════
          Positioned(left: 0, right: 0, bottom: 24, child: _buildBottomStrip()),

          // ══════════════════════ أزرار جانبية ══════════════════════
          Positioned(
            right: 16,
            bottom: 110,
            child: Column(
              children: [
                _buildActionButton(Icons.my_location, _goToCurrentLocation),
                const SizedBox(height: 8),
                _buildActionButton(Icons.add_location, _createEvent),
                const SizedBox(height: 8),
                _buildActionButton(Icons.auto_awesome, _showSerendipityList),
                const SizedBox(height: 8),
                _buildActionButton(Icons.military_tech, () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const XpBadgesScreen()),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: MapColors.bg.withOpacity(0.8),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: MapColors.text, size: 22),
        ),
      );
}
