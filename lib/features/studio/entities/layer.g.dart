// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'layer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VideoLayer _$VideoLayerFromJson(Map<String, dynamic> json) => VideoLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  source: MediaSource.fromJson(json['source'] as Map<String, dynamic>),
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  sourceStart: (json['sourceStart'] as num?)?.toInt() ?? 0,
  sourceEnd: (json['sourceEnd'] as num?)?.toInt(),
  speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
  volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
  transform: StudioTransform.fromJson(
    json['transform'] as Map<String, dynamic>,
  ),
  caption: json['caption'] as String?,
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$VideoLayerToJson(VideoLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackId': instance.trackId,
      'source': instance.source,
      'start': instance.start,
      'duration': instance.duration,
      'sourceStart': instance.sourceStart,
      'sourceEnd': instance.sourceEnd,
      'speed': instance.speed,
      'volume': instance.volume,
      'transform': instance.transform,
      'caption': instance.caption,
      'runtimeType': instance.$type,
    };

ImageLayer _$ImageLayerFromJson(Map<String, dynamic> json) => ImageLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  source: MediaSource.fromJson(json['source'] as Map<String, dynamic>),
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  transform: StudioTransform.fromJson(
    json['transform'] as Map<String, dynamic>,
  ),
  inAnimation: json['inAnimation'] == null
      ? const Duration(milliseconds: 300)
      : Duration(microseconds: (json['inAnimation'] as num).toInt()),
  outAnimation: json['outAnimation'] == null
      ? const Duration(milliseconds: 300)
      : Duration(microseconds: (json['outAnimation'] as num).toInt()),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$ImageLayerToJson(ImageLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackId': instance.trackId,
      'source': instance.source,
      'start': instance.start,
      'duration': instance.duration,
      'transform': instance.transform,
      'inAnimation': instance.inAnimation.inMicroseconds,
      'outAnimation': instance.outAnimation.inMicroseconds,
      'runtimeType': instance.$type,
    };

TextLayer _$TextLayerFromJson(Map<String, dynamic> json) => TextLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  text: json['text'] as String,
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  transform: StudioTransform.fromJson(
    json['transform'] as Map<String, dynamic>,
  ),
  preset: json['preset'] == null
      ? StudioTextPreset.defaultPreset
      : StudioTextPreset.fromJson(json['preset'] as Map<String, dynamic>),
  hashtags:
      (json['hashtags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  mentions:
      (json['mentions'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$TextLayerToJson(TextLayer instance) => <String, dynamic>{
  'id': instance.id,
  'trackId': instance.trackId,
  'text': instance.text,
  'start': instance.start,
  'duration': instance.duration,
  'transform': instance.transform,
  'preset': instance.preset,
  'hashtags': instance.hashtags,
  'mentions': instance.mentions,
  'runtimeType': instance.$type,
};

StickerLayer _$StickerLayerFromJson(Map<String, dynamic> json) => StickerLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  kind: $enumDecode(_$StickerKindEnumMap, json['kind']),
  payload: json['payload'] as String,
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  transform: StudioTransform.fromJson(
    json['transform'] as Map<String, dynamic>,
  ),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$StickerLayerToJson(StickerLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackId': instance.trackId,
      'kind': _$StickerKindEnumMap[instance.kind]!,
      'payload': instance.payload,
      'start': instance.start,
      'duration': instance.duration,
      'transform': instance.transform,
      'runtimeType': instance.$type,
    };

const _$StickerKindEnumMap = {
  StickerKind.emoji: 'emoji',
  StickerKind.gif: 'gif',
  StickerKind.png: 'png',
  StickerKind.animated: 'animated',
};

EffectLayer _$EffectLayerFromJson(Map<String, dynamic> json) => EffectLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  effectId: json['effectId'] as String,
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  params: json['params'] as Map<String, dynamic>? ?? const {},
  transform: StudioTransform.fromJson(
    json['transform'] as Map<String, dynamic>,
  ),
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$EffectLayerToJson(EffectLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackId': instance.trackId,
      'effectId': instance.effectId,
      'start': instance.start,
      'duration': instance.duration,
      'params': instance.params,
      'transform': instance.transform,
      'runtimeType': instance.$type,
    };

AudioLayer _$AudioLayerFromJson(Map<String, dynamic> json) => AudioLayer(
  id: json['id'] as StudioId,
  trackId: json['trackId'] as StudioId,
  source: MediaSource.fromJson(json['source'] as Map<String, dynamic>),
  start: (json['start'] as num).toInt(),
  duration: (json['duration'] as num).toInt(),
  sourceStart: (json['sourceStart'] as num?)?.toInt() ?? 0,
  volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
  speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
  loop: json['loop'] as bool? ?? false,
  fadeInMs: (json['fadeInMs'] as num?)?.toInt() ?? 0,
  fadeOutMs: (json['fadeOutMs'] as num?)?.toInt() ?? 0,
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$AudioLayerToJson(AudioLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackId': instance.trackId,
      'source': instance.source,
      'start': instance.start,
      'duration': instance.duration,
      'sourceStart': instance.sourceStart,
      'volume': instance.volume,
      'speed': instance.speed,
      'loop': instance.loop,
      'fadeInMs': instance.fadeInMs,
      'fadeOutMs': instance.fadeOutMs,
      'runtimeType': instance.$type,
    };

_StudioTextPreset _$StudioTextPresetFromJson(Map<String, dynamic> json) =>
    _StudioTextPreset(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 48,
      color: json['color'] == null
          ? const Color(0xFFFFFFFF)
          : const ColorConverter().fromJson((json['color'] as num).toInt()),
      strokeColor: json['strokeColor'] == null
          ? const Color(0xFF0B0F14)
          : const ColorConverter().fromJson(
              (json['strokeColor'] as num).toInt(),
            ),
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 2.0,
      backgroundColor:
          _$JsonConverterFromJson<int, Color>(
            json['backgroundColor'],
            const ColorConverter().fromJson,
          ) ??
          null,
      align: json['align'] == null
          ? TextAlign.center
          : const TextAlignConverter().fromJson(json['align'] as String),
      fontFamily: json['fontFamily'] as String? ?? 'Inter',
      fontWeight: json['fontWeight'] == null
          ? FontWeight.w700
          : const FontWeightConverter().fromJson(
              (json['fontWeight'] as num).toInt(),
            ),
      height: (json['height'] as num?)?.toDouble() ?? 1.2,
      animation:
          $enumDecodeNullable(_$TextAnimationKindEnumMap, json['animation']) ??
          TextAnimationKind.none,
    );

Map<String, dynamic> _$StudioTextPresetToJson(_StudioTextPreset instance) =>
    <String, dynamic>{
      'fontSize': instance.fontSize,
      'color': const ColorConverter().toJson(instance.color),
      'strokeColor': const ColorConverter().toJson(instance.strokeColor),
      'strokeWidth': instance.strokeWidth,
      'backgroundColor': _$JsonConverterToJson<int, Color>(
        instance.backgroundColor,
        const ColorConverter().toJson,
      ),
      'align': const TextAlignConverter().toJson(instance.align),
      'fontFamily': instance.fontFamily,
      'fontWeight': const FontWeightConverter().toJson(instance.fontWeight),
      'height': instance.height,
      'animation': _$TextAnimationKindEnumMap[instance.animation]!,
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$TextAnimationKindEnumMap = {
  TextAnimationKind.none: 'none',
  TextAnimationKind.fadeIn: 'fadeIn',
  TextAnimationKind.popIn: 'popIn',
  TextAnimationKind.typewriter: 'typewriter',
  TextAnimationKind.slideUp: 'slideUp',
  TextAnimationKind.wordByWord: 'wordByWord',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
