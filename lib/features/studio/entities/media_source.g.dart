// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaSourceFile _$MediaSourceFileFromJson(Map<String, dynamic> json) =>
    MediaSourceFile(
      id: json['id'] as StudioId,
      path: json['path'] as String,
      mimeType: json['mimeType'] as String,
      duration: (json['duration'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      rotationDegrees: (json['rotationDegrees'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      thumbnailPath: json['thumbnailPath'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$MediaSourceFileToJson(MediaSourceFile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'path': instance.path,
      'mimeType': instance.mimeType,
      'duration': instance.duration,
      'width': instance.width,
      'height': instance.height,
      'rotationDegrees': instance.rotationDegrees,
      'sizeBytes': instance.sizeBytes,
      'thumbnailPath': instance.thumbnailPath,
      'createdAt': instance.createdAt?.toIso8601String(),
      'runtimeType': instance.$type,
    };

MediaSourceAsset _$MediaSourceAssetFromJson(Map<String, dynamic> json) =>
    MediaSourceAsset(
      id: json['id'] as StudioId,
      assetKey: json['assetKey'] as String,
      mimeType: json['mimeType'] as String,
      duration: (json['duration'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$MediaSourceAssetToJson(MediaSourceAsset instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assetKey': instance.assetKey,
      'mimeType': instance.mimeType,
      'duration': instance.duration,
      'width': instance.width,
      'height': instance.height,
      'runtimeType': instance.$type,
    };

MediaSourceRemote _$MediaSourceRemoteFromJson(Map<String, dynamic> json) =>
    MediaSourceRemote(
      id: json['id'] as StudioId,
      url: json['url'] as String,
      mimeType: json['mimeType'] as String,
      duration: (json['duration'] as num).toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$MediaSourceRemoteToJson(MediaSourceRemote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'mimeType': instance.mimeType,
      'duration': instance.duration,
      'width': instance.width,
      'height': instance.height,
      'thumbnailUrl': instance.thumbnailUrl,
      'runtimeType': instance.$type,
    };

MediaSourceGenerated _$MediaSourceGeneratedFromJson(
  Map<String, dynamic> json,
) => MediaSourceGenerated(
  id: json['id'] as StudioId,
  kind: $enumDecode(_$GeneratedKindEnumMap, json['kind']),
  duration: (json['duration'] as num).toInt(),
  width: (json['width'] as num).toInt(),
  height: (json['height'] as num).toInt(),
  params: json['params'] as Map<String, dynamic>?,
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$MediaSourceGeneratedToJson(
  MediaSourceGenerated instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$GeneratedKindEnumMap[instance.kind]!,
  'duration': instance.duration,
  'width': instance.width,
  'height': instance.height,
  'params': instance.params,
  'runtimeType': instance.$type,
};

const _$GeneratedKindEnumMap = {
  GeneratedKind.solidColor: 'solidColor',
  GeneratedKind.gradient: 'gradient',
  GeneratedKind.textCard: 'textCard',
  GeneratedKind.aiAvatar: 'aiAvatar',
  GeneratedKind.aiVoiceover: 'aiVoiceover',
  GeneratedKind.noise: 'noise',
};
