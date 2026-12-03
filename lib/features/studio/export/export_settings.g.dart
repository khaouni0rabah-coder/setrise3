// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExportSettings _$ExportSettingsFromJson(Map<String, dynamic> json) =>
    _ExportSettings(
      format:
          $enumDecodeNullable(_$ExportFormatEnumMap, json['format']) ??
          ExportFormat.mp4H264,
      quality:
          $enumDecodeNullable(_$ExportQualityEnumMap, json['quality']) ??
          ExportQuality.high,
      fps: (json['fps'] as num?)?.toInt() ?? 30,
      aspectRatio: $enumDecode(_$AspectRatioPresetEnumMap, json['aspectRatio']),
      includeAudio: json['includeAudio'] as bool? ?? true,
      includeStickers: json['includeStickers'] as bool? ?? true,
      includeText: json['includeText'] as bool? ?? true,
      includeEffects: json['includeEffects'] as bool? ?? true,
      videoBitrateMbps: (json['videoBitrateMbps'] as num?)?.toInt() ?? 8,
      audioBitrateKbps: (json['audioBitrateKbps'] as num?)?.toInt() ?? 128,
      audioChannels: (json['audioChannels'] as num?)?.toInt() ?? 2,
      audioSampleRate: (json['audioSampleRate'] as num?)?.toInt() ?? 48000,
      outputPathOverride: json['outputPathOverride'] as String?,
      filterId: json['filterId'] as String? ?? 'none',
    );

Map<String, dynamic> _$ExportSettingsToJson(_ExportSettings instance) =>
    <String, dynamic>{
      'format': _$ExportFormatEnumMap[instance.format]!,
      'quality': _$ExportQualityEnumMap[instance.quality]!,
      'fps': instance.fps,
      'aspectRatio': _$AspectRatioPresetEnumMap[instance.aspectRatio]!,
      'includeAudio': instance.includeAudio,
      'includeStickers': instance.includeStickers,
      'includeText': instance.includeText,
      'includeEffects': instance.includeEffects,
      'videoBitrateMbps': instance.videoBitrateMbps,
      'audioBitrateKbps': instance.audioBitrateKbps,
      'audioChannels': instance.audioChannels,
      'audioSampleRate': instance.audioSampleRate,
      'outputPathOverride': instance.outputPathOverride,
      'filterId': instance.filterId,
    };

const _$ExportFormatEnumMap = {
  ExportFormat.mp4H264: 'mp4H264',
  ExportFormat.mp4H265: 'mp4H265',
  ExportFormat.mov: 'mov',
  ExportFormat.webm: 'webm',
  ExportFormat.gif: 'gif',
};

const _$ExportQualityEnumMap = {
  ExportQuality.draft: 'draft',
  ExportQuality.standard: 'standard',
  ExportQuality.high: 'high',
  ExportQuality.ultra: 'ultra',
};

const _$AspectRatioPresetEnumMap = {
  AspectRatioPreset.vertical9x16: 'vertical9x16',
  AspectRatioPreset.vertical4x5: 'vertical4x5',
  AspectRatioPreset.square1x1: 'square1x1',
  AspectRatioPreset.horizontal16x9: 'horizontal16x9',
  AspectRatioPreset.horizontal4x3: 'horizontal4x3',
};
