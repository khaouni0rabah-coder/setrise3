// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudioTrack _$StudioTrackFromJson(Map<String, dynamic> json) => _StudioTrack(
  id: json['id'] as StudioId,
  kind: $enumDecode(_$TrackKindEnumMap, json['kind']),
  name: json['name'] as String? ?? 'Track',
  enabled: json['enabled'] as bool? ?? true,
  volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
  opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
  locked: json['locked'] as bool? ?? false,
  hidden: json['hidden'] as bool? ?? false,
  z: (json['z'] as num).toInt(),
  layerIds:
      (json['layerIds'] as List<dynamic>?)
          ?.map((e) => e as StudioId)
          .toList() ??
      const [],
);

Map<String, dynamic> _$StudioTrackToJson(_StudioTrack instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$TrackKindEnumMap[instance.kind]!,
      'name': instance.name,
      'enabled': instance.enabled,
      'volume': instance.volume,
      'opacity': instance.opacity,
      'locked': instance.locked,
      'hidden': instance.hidden,
      'z': instance.z,
      'layerIds': instance.layerIds,
    };

const _$TrackKindEnumMap = {
  TrackKind.video: 'video',
  TrackKind.image: 'image',
  TrackKind.effect: 'effect',
  TrackKind.sticker: 'sticker',
  TrackKind.text: 'text',
  TrackKind.music: 'music',
  TrackKind.voiceover: 'voiceover',
  TrackKind.sfx: 'sfx',
};
