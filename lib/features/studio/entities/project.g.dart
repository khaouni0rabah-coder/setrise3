// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudioProject _$StudioProjectFromJson(Map<String, dynamic> json) =>
    _StudioProject(
      id: json['id'] as StudioId,
      name: json['name'] as String? ?? 'Untitled',
      aspectRatio:
          $enumDecodeNullable(
            _$AspectRatioPresetEnumMap,
            json['aspectRatio'],
          ) ??
          AspectRatioPreset.vertical9x16,
      targetHeight: (json['targetHeight'] as num?)?.toInt() ?? 1080,
      fps: (json['fps'] as num?)?.toInt() ?? 30,
      masterAudioTrackId: json['masterAudioTrackId'] as StudioId?,
      tracks:
          (json['tracks'] as List<dynamic>?)
              ?.map((e) => StudioTrack.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      layers:
          (json['layers'] as List<dynamic>?)
              ?.map((e) => StudioLayer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      sources:
          (json['sources'] as List<dynamic>?)
              ?.map((e) => MediaSource.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      duration: (json['duration'] as num?)?.toInt(),
      stage:
          $enumDecodeNullable(_$ProjectStageEnumMap, json['stage']) ??
          ProjectStage.draft,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      coverPath: json['coverPath'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$StudioProjectToJson(_StudioProject instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'aspectRatio': _$AspectRatioPresetEnumMap[instance.aspectRatio]!,
      'targetHeight': instance.targetHeight,
      'fps': instance.fps,
      'masterAudioTrackId': instance.masterAudioTrackId,
      'tracks': instance.tracks,
      'layers': instance.layers,
      'sources': instance.sources,
      'duration': instance.duration,
      'stage': _$ProjectStageEnumMap[instance.stage]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'coverPath': instance.coverPath,
      'metadata': instance.metadata,
    };

const _$AspectRatioPresetEnumMap = {
  AspectRatioPreset.vertical9x16: 'vertical9x16',
  AspectRatioPreset.vertical4x5: 'vertical4x5',
  AspectRatioPreset.square1x1: 'square1x1',
  AspectRatioPreset.horizontal16x9: 'horizontal16x9',
  AspectRatioPreset.horizontal4x3: 'horizontal4x3',
};

const _$ProjectStageEnumMap = {
  ProjectStage.draft: 'draft',
  ProjectStage.editing: 'editing',
  ProjectStage.rendering: 'rendering',
  ProjectStage.exporting: 'exporting',
  ProjectStage.uploading: 'uploading',
  ProjectStage.published: 'published',
  ProjectStage.failed: 'failed',
};
