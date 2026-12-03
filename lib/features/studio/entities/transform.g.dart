// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transform.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudioTransform _$StudioTransformFromJson(Map<String, dynamic> json) =>
    _StudioTransform(
      position: json['position'] == null
          ? const Offset(0.5, 0.5)
          : const OffsetConverter().fromJson(json['position'] as List<double>),
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotationDegrees: (json['rotationDegrees'] as num?)?.toDouble() ?? 0.0,
      anchor: json['anchor'] == null
          ? const Offset(0.5, 0.5)
          : const OffsetConverter().fromJson(json['anchor'] as List<double>),
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      flipX: json['flipX'] as bool? ?? false,
      flipY: json['flipY'] as bool? ?? false,
      blendMode:
          $enumDecodeNullable(_$BlendModeEnumMap, json['blendMode']) ?? null,
    );

Map<String, dynamic> _$StudioTransformToJson(_StudioTransform instance) =>
    <String, dynamic>{
      'position': const OffsetConverter().toJson(instance.position),
      'scale': instance.scale,
      'rotationDegrees': instance.rotationDegrees,
      'anchor': const OffsetConverter().toJson(instance.anchor),
      'opacity': instance.opacity,
      'flipX': instance.flipX,
      'flipY': instance.flipY,
      'blendMode': _$BlendModeEnumMap[instance.blendMode],
    };

const _$BlendModeEnumMap = {
  BlendMode.clear: 'clear',
  BlendMode.src: 'src',
  BlendMode.dst: 'dst',
  BlendMode.srcOver: 'srcOver',
  BlendMode.dstOver: 'dstOver',
  BlendMode.srcIn: 'srcIn',
  BlendMode.dstIn: 'dstIn',
  BlendMode.srcOut: 'srcOut',
  BlendMode.dstOut: 'dstOut',
  BlendMode.srcATop: 'srcATop',
  BlendMode.dstATop: 'dstATop',
  BlendMode.xor: 'xor',
  BlendMode.plus: 'plus',
  BlendMode.modulate: 'modulate',
  BlendMode.screen: 'screen',
  BlendMode.overlay: 'overlay',
  BlendMode.darken: 'darken',
  BlendMode.lighten: 'lighten',
  BlendMode.colorDodge: 'colorDodge',
  BlendMode.colorBurn: 'colorBurn',
  BlendMode.hardLight: 'hardLight',
  BlendMode.softLight: 'softLight',
  BlendMode.difference: 'difference',
  BlendMode.exclusion: 'exclusion',
  BlendMode.multiply: 'multiply',
  BlendMode.hue: 'hue',
  BlendMode.saturation: 'saturation',
  BlendMode.color: 'color',
  BlendMode.luminosity: 'luminosity',
};
