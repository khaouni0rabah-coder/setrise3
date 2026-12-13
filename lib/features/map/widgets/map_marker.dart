import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart';
import '../models/map_story_model.dart';
import '../models/hotspot_model.dart';
import '../models/place_model.dart';
import '../models/challenge_model.dart';
import '../models/event_model.dart';

/// OpenStreetMap markers (flutter_map). Each marker is a coloured pin
/// widget; tapping it runs [onTap] (no Google InfoWindow equivalent).
class MapMarker {
  static fm.Marker _pin({
    required String id,
    required double lat,
    required double lng,
    required Color color,
    required VoidCallback onTap,
  }) {
    return fm.Marker(
      key: ValueKey(id),
      point: LatLng(lat, lng),
      width: 40,
      height: 40,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: onTap,
        child: Icon(Icons.location_on, color: color, size: 36),
      ),
    );
  }

  static fm.Marker buildStoryMarker(MapStoryModel story, VoidCallback onTap) {
    return _pin(
      id: story.id,
      lat: story.lat,
      lng: story.lng,
      color: story.isLive ? Colors.red : Colors.deepPurple,
      onTap: onTap,
    );
  }

  static fm.Marker buildHotspotMarker(HotspotModel hotspot, VoidCallback onTap) {
    return _pin(
      id: hotspot.id,
      lat: hotspot.lat,
      lng: hotspot.lng,
      color: Colors.deepOrange,
      onTap: onTap,
    );
  }

  static fm.Marker buildPlaceMarker(PlaceModel place, VoidCallback onTap) {
    return _pin(
      id: place.id,
      lat: place.lat,
      lng: place.lng,
      color: Colors.blue,
      onTap: onTap,
    );
  }

  static fm.Marker buildChallengeMarker(ChallengeModel challenge, VoidCallback onTap) {
    return _pin(
      id: challenge.id,
      lat: challenge.lat,
      lng: challenge.lng,
      color: Colors.amber,
      onTap: onTap,
    );
  }

  static fm.Marker buildEventMarker(EventModel event, VoidCallback onTap) {
    return _pin(
      id: event.id,
      lat: event.lat,
      lng: event.lng,
      color: Colors.green,
      onTap: onTap,
    );
  }
}
