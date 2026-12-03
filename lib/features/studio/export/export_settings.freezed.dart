// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExportSettings {

 ExportFormat get format; ExportQuality get quality; int get fps; AspectRatioPreset get aspectRatio; bool get includeAudio; bool get includeStickers; bool get includeText; bool get includeEffects; int get videoBitrateMbps; int get audioBitrateKbps; int get audioChannels; int get audioSampleRate; String? get outputPathOverride;/// Color filter to apply during export (e.g. 'warm', 'cool', 'sepia').
/// 'none' = no filter. See [FilterRegistry].
 String get filterId;
/// Create a copy of ExportSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportSettingsCopyWith<ExportSettings> get copyWith => _$ExportSettingsCopyWithImpl<ExportSettings>(this as ExportSettings, _$identity);

  /// Serializes this ExportSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportSettings&&(identical(other.format, format) || other.format == format)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.fps, fps) || other.fps == fps)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.includeAudio, includeAudio) || other.includeAudio == includeAudio)&&(identical(other.includeStickers, includeStickers) || other.includeStickers == includeStickers)&&(identical(other.includeText, includeText) || other.includeText == includeText)&&(identical(other.includeEffects, includeEffects) || other.includeEffects == includeEffects)&&(identical(other.videoBitrateMbps, videoBitrateMbps) || other.videoBitrateMbps == videoBitrateMbps)&&(identical(other.audioBitrateKbps, audioBitrateKbps) || other.audioBitrateKbps == audioBitrateKbps)&&(identical(other.audioChannels, audioChannels) || other.audioChannels == audioChannels)&&(identical(other.audioSampleRate, audioSampleRate) || other.audioSampleRate == audioSampleRate)&&(identical(other.outputPathOverride, outputPathOverride) || other.outputPathOverride == outputPathOverride)&&(identical(other.filterId, filterId) || other.filterId == filterId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,format,quality,fps,aspectRatio,includeAudio,includeStickers,includeText,includeEffects,videoBitrateMbps,audioBitrateKbps,audioChannels,audioSampleRate,outputPathOverride,filterId);

@override
String toString() {
  return 'ExportSettings(format: $format, quality: $quality, fps: $fps, aspectRatio: $aspectRatio, includeAudio: $includeAudio, includeStickers: $includeStickers, includeText: $includeText, includeEffects: $includeEffects, videoBitrateMbps: $videoBitrateMbps, audioBitrateKbps: $audioBitrateKbps, audioChannels: $audioChannels, audioSampleRate: $audioSampleRate, outputPathOverride: $outputPathOverride, filterId: $filterId)';
}


}

/// @nodoc
abstract mixin class $ExportSettingsCopyWith<$Res>  {
  factory $ExportSettingsCopyWith(ExportSettings value, $Res Function(ExportSettings) _then) = _$ExportSettingsCopyWithImpl;
@useResult
$Res call({
 ExportFormat format, ExportQuality quality, int fps, AspectRatioPreset aspectRatio, bool includeAudio, bool includeStickers, bool includeText, bool includeEffects, int videoBitrateMbps, int audioBitrateKbps, int audioChannels, int audioSampleRate, String? outputPathOverride, String filterId
});




}
/// @nodoc
class _$ExportSettingsCopyWithImpl<$Res>
    implements $ExportSettingsCopyWith<$Res> {
  _$ExportSettingsCopyWithImpl(this._self, this._then);

  final ExportSettings _self;
  final $Res Function(ExportSettings) _then;

/// Create a copy of ExportSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? quality = null,Object? fps = null,Object? aspectRatio = null,Object? includeAudio = null,Object? includeStickers = null,Object? includeText = null,Object? includeEffects = null,Object? videoBitrateMbps = null,Object? audioBitrateKbps = null,Object? audioChannels = null,Object? audioSampleRate = null,Object? outputPathOverride = freezed,Object? filterId = null,}) {
  return _then(_self.copyWith(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ExportQuality,fps: null == fps ? _self.fps : fps // ignore: cast_nullable_to_non_nullable
as int,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as AspectRatioPreset,includeAudio: null == includeAudio ? _self.includeAudio : includeAudio // ignore: cast_nullable_to_non_nullable
as bool,includeStickers: null == includeStickers ? _self.includeStickers : includeStickers // ignore: cast_nullable_to_non_nullable
as bool,includeText: null == includeText ? _self.includeText : includeText // ignore: cast_nullable_to_non_nullable
as bool,includeEffects: null == includeEffects ? _self.includeEffects : includeEffects // ignore: cast_nullable_to_non_nullable
as bool,videoBitrateMbps: null == videoBitrateMbps ? _self.videoBitrateMbps : videoBitrateMbps // ignore: cast_nullable_to_non_nullable
as int,audioBitrateKbps: null == audioBitrateKbps ? _self.audioBitrateKbps : audioBitrateKbps // ignore: cast_nullable_to_non_nullable
as int,audioChannels: null == audioChannels ? _self.audioChannels : audioChannels // ignore: cast_nullable_to_non_nullable
as int,audioSampleRate: null == audioSampleRate ? _self.audioSampleRate : audioSampleRate // ignore: cast_nullable_to_non_nullable
as int,outputPathOverride: freezed == outputPathOverride ? _self.outputPathOverride : outputPathOverride // ignore: cast_nullable_to_non_nullable
as String?,filterId: null == filterId ? _self.filterId : filterId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportSettings].
extension ExportSettingsPatterns on ExportSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportSettings value)  $default,){
final _that = this;
switch (_that) {
case _ExportSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ExportSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ExportFormat format,  ExportQuality quality,  int fps,  AspectRatioPreset aspectRatio,  bool includeAudio,  bool includeStickers,  bool includeText,  bool includeEffects,  int videoBitrateMbps,  int audioBitrateKbps,  int audioChannels,  int audioSampleRate,  String? outputPathOverride,  String filterId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportSettings() when $default != null:
return $default(_that.format,_that.quality,_that.fps,_that.aspectRatio,_that.includeAudio,_that.includeStickers,_that.includeText,_that.includeEffects,_that.videoBitrateMbps,_that.audioBitrateKbps,_that.audioChannels,_that.audioSampleRate,_that.outputPathOverride,_that.filterId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ExportFormat format,  ExportQuality quality,  int fps,  AspectRatioPreset aspectRatio,  bool includeAudio,  bool includeStickers,  bool includeText,  bool includeEffects,  int videoBitrateMbps,  int audioBitrateKbps,  int audioChannels,  int audioSampleRate,  String? outputPathOverride,  String filterId)  $default,) {final _that = this;
switch (_that) {
case _ExportSettings():
return $default(_that.format,_that.quality,_that.fps,_that.aspectRatio,_that.includeAudio,_that.includeStickers,_that.includeText,_that.includeEffects,_that.videoBitrateMbps,_that.audioBitrateKbps,_that.audioChannels,_that.audioSampleRate,_that.outputPathOverride,_that.filterId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ExportFormat format,  ExportQuality quality,  int fps,  AspectRatioPreset aspectRatio,  bool includeAudio,  bool includeStickers,  bool includeText,  bool includeEffects,  int videoBitrateMbps,  int audioBitrateKbps,  int audioChannels,  int audioSampleRate,  String? outputPathOverride,  String filterId)?  $default,) {final _that = this;
switch (_that) {
case _ExportSettings() when $default != null:
return $default(_that.format,_that.quality,_that.fps,_that.aspectRatio,_that.includeAudio,_that.includeStickers,_that.includeText,_that.includeEffects,_that.videoBitrateMbps,_that.audioBitrateKbps,_that.audioChannels,_that.audioSampleRate,_that.outputPathOverride,_that.filterId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportSettings extends ExportSettings {
  const _ExportSettings({this.format = ExportFormat.mp4H264, this.quality = ExportQuality.high, this.fps = 30, required this.aspectRatio, this.includeAudio = true, this.includeStickers = true, this.includeText = true, this.includeEffects = true, this.videoBitrateMbps = 8, this.audioBitrateKbps = 128, this.audioChannels = 2, this.audioSampleRate = 48000, this.outputPathOverride, this.filterId = 'none'}): super._();
  factory _ExportSettings.fromJson(Map<String, dynamic> json) => _$ExportSettingsFromJson(json);

@override@JsonKey() final  ExportFormat format;
@override@JsonKey() final  ExportQuality quality;
@override@JsonKey() final  int fps;
@override final  AspectRatioPreset aspectRatio;
@override@JsonKey() final  bool includeAudio;
@override@JsonKey() final  bool includeStickers;
@override@JsonKey() final  bool includeText;
@override@JsonKey() final  bool includeEffects;
@override@JsonKey() final  int videoBitrateMbps;
@override@JsonKey() final  int audioBitrateKbps;
@override@JsonKey() final  int audioChannels;
@override@JsonKey() final  int audioSampleRate;
@override final  String? outputPathOverride;
/// Color filter to apply during export (e.g. 'warm', 'cool', 'sepia').
/// 'none' = no filter. See [FilterRegistry].
@override@JsonKey() final  String filterId;

/// Create a copy of ExportSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportSettingsCopyWith<_ExportSettings> get copyWith => __$ExportSettingsCopyWithImpl<_ExportSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportSettings&&(identical(other.format, format) || other.format == format)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.fps, fps) || other.fps == fps)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.includeAudio, includeAudio) || other.includeAudio == includeAudio)&&(identical(other.includeStickers, includeStickers) || other.includeStickers == includeStickers)&&(identical(other.includeText, includeText) || other.includeText == includeText)&&(identical(other.includeEffects, includeEffects) || other.includeEffects == includeEffects)&&(identical(other.videoBitrateMbps, videoBitrateMbps) || other.videoBitrateMbps == videoBitrateMbps)&&(identical(other.audioBitrateKbps, audioBitrateKbps) || other.audioBitrateKbps == audioBitrateKbps)&&(identical(other.audioChannels, audioChannels) || other.audioChannels == audioChannels)&&(identical(other.audioSampleRate, audioSampleRate) || other.audioSampleRate == audioSampleRate)&&(identical(other.outputPathOverride, outputPathOverride) || other.outputPathOverride == outputPathOverride)&&(identical(other.filterId, filterId) || other.filterId == filterId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,format,quality,fps,aspectRatio,includeAudio,includeStickers,includeText,includeEffects,videoBitrateMbps,audioBitrateKbps,audioChannels,audioSampleRate,outputPathOverride,filterId);

@override
String toString() {
  return 'ExportSettings(format: $format, quality: $quality, fps: $fps, aspectRatio: $aspectRatio, includeAudio: $includeAudio, includeStickers: $includeStickers, includeText: $includeText, includeEffects: $includeEffects, videoBitrateMbps: $videoBitrateMbps, audioBitrateKbps: $audioBitrateKbps, audioChannels: $audioChannels, audioSampleRate: $audioSampleRate, outputPathOverride: $outputPathOverride, filterId: $filterId)';
}


}

/// @nodoc
abstract mixin class _$ExportSettingsCopyWith<$Res> implements $ExportSettingsCopyWith<$Res> {
  factory _$ExportSettingsCopyWith(_ExportSettings value, $Res Function(_ExportSettings) _then) = __$ExportSettingsCopyWithImpl;
@override @useResult
$Res call({
 ExportFormat format, ExportQuality quality, int fps, AspectRatioPreset aspectRatio, bool includeAudio, bool includeStickers, bool includeText, bool includeEffects, int videoBitrateMbps, int audioBitrateKbps, int audioChannels, int audioSampleRate, String? outputPathOverride, String filterId
});




}
/// @nodoc
class __$ExportSettingsCopyWithImpl<$Res>
    implements _$ExportSettingsCopyWith<$Res> {
  __$ExportSettingsCopyWithImpl(this._self, this._then);

  final _ExportSettings _self;
  final $Res Function(_ExportSettings) _then;

/// Create a copy of ExportSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? quality = null,Object? fps = null,Object? aspectRatio = null,Object? includeAudio = null,Object? includeStickers = null,Object? includeText = null,Object? includeEffects = null,Object? videoBitrateMbps = null,Object? audioBitrateKbps = null,Object? audioChannels = null,Object? audioSampleRate = null,Object? outputPathOverride = freezed,Object? filterId = null,}) {
  return _then(_ExportSettings(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as ExportFormat,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as ExportQuality,fps: null == fps ? _self.fps : fps // ignore: cast_nullable_to_non_nullable
as int,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as AspectRatioPreset,includeAudio: null == includeAudio ? _self.includeAudio : includeAudio // ignore: cast_nullable_to_non_nullable
as bool,includeStickers: null == includeStickers ? _self.includeStickers : includeStickers // ignore: cast_nullable_to_non_nullable
as bool,includeText: null == includeText ? _self.includeText : includeText // ignore: cast_nullable_to_non_nullable
as bool,includeEffects: null == includeEffects ? _self.includeEffects : includeEffects // ignore: cast_nullable_to_non_nullable
as bool,videoBitrateMbps: null == videoBitrateMbps ? _self.videoBitrateMbps : videoBitrateMbps // ignore: cast_nullable_to_non_nullable
as int,audioBitrateKbps: null == audioBitrateKbps ? _self.audioBitrateKbps : audioBitrateKbps // ignore: cast_nullable_to_non_nullable
as int,audioChannels: null == audioChannels ? _self.audioChannels : audioChannels // ignore: cast_nullable_to_non_nullable
as int,audioSampleRate: null == audioSampleRate ? _self.audioSampleRate : audioSampleRate // ignore: cast_nullable_to_non_nullable
as int,outputPathOverride: freezed == outputPathOverride ? _self.outputPathOverride : outputPathOverride // ignore: cast_nullable_to_non_nullable
as String?,filterId: null == filterId ? _self.filterId : filterId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
