// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'layer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
StudioLayer _$StudioLayerFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'video':
          return VideoLayer.fromJson(
            json
          );
                case 'image':
          return ImageLayer.fromJson(
            json
          );
                case 'text':
          return TextLayer.fromJson(
            json
          );
                case 'sticker':
          return StickerLayer.fromJson(
            json
          );
                case 'effect':
          return EffectLayer.fromJson(
            json
          );
                case 'audio':
          return AudioLayer.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'StudioLayer',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$StudioLayer {

 StudioId get id; StudioId get trackId; Microseconds get start; Microseconds get duration;
/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioLayerCopyWith<StudioLayer> get copyWith => _$StudioLayerCopyWithImpl<StudioLayer>(this as StudioLayer, _$identity);

  /// Serializes this StudioLayer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,start,duration);

@override
String toString() {
  return 'StudioLayer(id: $id, trackId: $trackId, start: $start, duration: $duration)';
}


}

/// @nodoc
abstract mixin class $StudioLayerCopyWith<$Res>  {
  factory $StudioLayerCopyWith(StudioLayer value, $Res Function(StudioLayer) _then) = _$StudioLayerCopyWithImpl;
@useResult
$Res call({
 String id, String trackId, int start, int duration
});




}
/// @nodoc
class _$StudioLayerCopyWithImpl<$Res>
    implements $StudioLayerCopyWith<$Res> {
  _$StudioLayerCopyWithImpl(this._self, this._then);

  final StudioLayer _self;
  final $Res Function(StudioLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? trackId = null,Object? start = null,Object? duration = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StudioLayer].
extension StudioLayerPatterns on StudioLayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VideoLayer value)?  video,TResult Function( ImageLayer value)?  image,TResult Function( TextLayer value)?  text,TResult Function( StickerLayer value)?  sticker,TResult Function( EffectLayer value)?  effect,TResult Function( AudioLayer value)?  audio,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VideoLayer() when video != null:
return video(_that);case ImageLayer() when image != null:
return image(_that);case TextLayer() when text != null:
return text(_that);case StickerLayer() when sticker != null:
return sticker(_that);case EffectLayer() when effect != null:
return effect(_that);case AudioLayer() when audio != null:
return audio(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VideoLayer value)  video,required TResult Function( ImageLayer value)  image,required TResult Function( TextLayer value)  text,required TResult Function( StickerLayer value)  sticker,required TResult Function( EffectLayer value)  effect,required TResult Function( AudioLayer value)  audio,}){
final _that = this;
switch (_that) {
case VideoLayer():
return video(_that);case ImageLayer():
return image(_that);case TextLayer():
return text(_that);case StickerLayer():
return sticker(_that);case EffectLayer():
return effect(_that);case AudioLayer():
return audio(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VideoLayer value)?  video,TResult? Function( ImageLayer value)?  image,TResult? Function( TextLayer value)?  text,TResult? Function( StickerLayer value)?  sticker,TResult? Function( EffectLayer value)?  effect,TResult? Function( AudioLayer value)?  audio,}){
final _that = this;
switch (_that) {
case VideoLayer() when video != null:
return video(_that);case ImageLayer() when image != null:
return image(_that);case TextLayer() when text != null:
return text(_that);case StickerLayer() when sticker != null:
return sticker(_that);case EffectLayer() when effect != null:
return effect(_that);case AudioLayer() when audio != null:
return audio(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  Microseconds? sourceEnd,  double speed,  double volume,  StudioTransform transform,  String? caption)?  video,TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  StudioTransform transform,  Duration inAnimation,  Duration outAnimation)?  image,TResult Function( StudioId id,  StudioId trackId,  String text,  Microseconds start,  Microseconds duration,  StudioTransform transform,  StudioTextPreset preset,  List<String> hashtags,  List<String> mentions)?  text,TResult Function( StudioId id,  StudioId trackId,  StickerKind kind,  String payload,  Microseconds start,  Microseconds duration,  StudioTransform transform)?  sticker,TResult Function( StudioId id,  StudioId trackId,  String effectId,  Microseconds start,  Microseconds duration,  Map<String, dynamic> params,  StudioTransform transform)?  effect,TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  double volume,  double speed,  bool loop,  int fadeInMs,  int fadeOutMs)?  audio,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VideoLayer() when video != null:
return video(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.sourceEnd,_that.speed,_that.volume,_that.transform,_that.caption);case ImageLayer() when image != null:
return image(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.transform,_that.inAnimation,_that.outAnimation);case TextLayer() when text != null:
return text(_that.id,_that.trackId,_that.text,_that.start,_that.duration,_that.transform,_that.preset,_that.hashtags,_that.mentions);case StickerLayer() when sticker != null:
return sticker(_that.id,_that.trackId,_that.kind,_that.payload,_that.start,_that.duration,_that.transform);case EffectLayer() when effect != null:
return effect(_that.id,_that.trackId,_that.effectId,_that.start,_that.duration,_that.params,_that.transform);case AudioLayer() when audio != null:
return audio(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.volume,_that.speed,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  Microseconds? sourceEnd,  double speed,  double volume,  StudioTransform transform,  String? caption)  video,required TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  StudioTransform transform,  Duration inAnimation,  Duration outAnimation)  image,required TResult Function( StudioId id,  StudioId trackId,  String text,  Microseconds start,  Microseconds duration,  StudioTransform transform,  StudioTextPreset preset,  List<String> hashtags,  List<String> mentions)  text,required TResult Function( StudioId id,  StudioId trackId,  StickerKind kind,  String payload,  Microseconds start,  Microseconds duration,  StudioTransform transform)  sticker,required TResult Function( StudioId id,  StudioId trackId,  String effectId,  Microseconds start,  Microseconds duration,  Map<String, dynamic> params,  StudioTransform transform)  effect,required TResult Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  double volume,  double speed,  bool loop,  int fadeInMs,  int fadeOutMs)  audio,}) {final _that = this;
switch (_that) {
case VideoLayer():
return video(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.sourceEnd,_that.speed,_that.volume,_that.transform,_that.caption);case ImageLayer():
return image(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.transform,_that.inAnimation,_that.outAnimation);case TextLayer():
return text(_that.id,_that.trackId,_that.text,_that.start,_that.duration,_that.transform,_that.preset,_that.hashtags,_that.mentions);case StickerLayer():
return sticker(_that.id,_that.trackId,_that.kind,_that.payload,_that.start,_that.duration,_that.transform);case EffectLayer():
return effect(_that.id,_that.trackId,_that.effectId,_that.start,_that.duration,_that.params,_that.transform);case AudioLayer():
return audio(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.volume,_that.speed,_that.loop,_that.fadeInMs,_that.fadeOutMs);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  Microseconds? sourceEnd,  double speed,  double volume,  StudioTransform transform,  String? caption)?  video,TResult? Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  StudioTransform transform,  Duration inAnimation,  Duration outAnimation)?  image,TResult? Function( StudioId id,  StudioId trackId,  String text,  Microseconds start,  Microseconds duration,  StudioTransform transform,  StudioTextPreset preset,  List<String> hashtags,  List<String> mentions)?  text,TResult? Function( StudioId id,  StudioId trackId,  StickerKind kind,  String payload,  Microseconds start,  Microseconds duration,  StudioTransform transform)?  sticker,TResult? Function( StudioId id,  StudioId trackId,  String effectId,  Microseconds start,  Microseconds duration,  Map<String, dynamic> params,  StudioTransform transform)?  effect,TResult? Function( StudioId id,  StudioId trackId,  MediaSource source,  Microseconds start,  Microseconds duration,  Microseconds sourceStart,  double volume,  double speed,  bool loop,  int fadeInMs,  int fadeOutMs)?  audio,}) {final _that = this;
switch (_that) {
case VideoLayer() when video != null:
return video(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.sourceEnd,_that.speed,_that.volume,_that.transform,_that.caption);case ImageLayer() when image != null:
return image(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.transform,_that.inAnimation,_that.outAnimation);case TextLayer() when text != null:
return text(_that.id,_that.trackId,_that.text,_that.start,_that.duration,_that.transform,_that.preset,_that.hashtags,_that.mentions);case StickerLayer() when sticker != null:
return sticker(_that.id,_that.trackId,_that.kind,_that.payload,_that.start,_that.duration,_that.transform);case EffectLayer() when effect != null:
return effect(_that.id,_that.trackId,_that.effectId,_that.start,_that.duration,_that.params,_that.transform);case AudioLayer() when audio != null:
return audio(_that.id,_that.trackId,_that.source,_that.start,_that.duration,_that.sourceStart,_that.volume,_that.speed,_that.loop,_that.fadeInMs,_that.fadeOutMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class VideoLayer extends StudioLayer {
  const VideoLayer({required this.id, required this.trackId, required this.source, required this.start, required this.duration, this.sourceStart = 0, this.sourceEnd, this.speed = 1.0, this.volume = 1.0, required this.transform, this.caption, final  String? $type}): $type = $type ?? 'video',super._();
  factory VideoLayer.fromJson(Map<String, dynamic> json) => _$VideoLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  MediaSource source;
@override final  Microseconds start;
@override final  Microseconds duration;
@JsonKey() final  Microseconds sourceStart;
 final  Microseconds? sourceEnd;
@JsonKey() final  double speed;
@JsonKey() final  double volume;
 final  StudioTransform transform;
 final  String? caption;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VideoLayerCopyWith<VideoLayer> get copyWith => _$VideoLayerCopyWithImpl<VideoLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VideoLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VideoLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.source, source) || other.source == source)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.sourceStart, sourceStart) || other.sourceStart == sourceStart)&&(identical(other.sourceEnd, sourceEnd) || other.sourceEnd == sourceEnd)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.transform, transform) || other.transform == transform)&&(identical(other.caption, caption) || other.caption == caption));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,source,start,duration,sourceStart,sourceEnd,speed,volume,transform,caption);

@override
String toString() {
  return 'StudioLayer.video(id: $id, trackId: $trackId, source: $source, start: $start, duration: $duration, sourceStart: $sourceStart, sourceEnd: $sourceEnd, speed: $speed, volume: $volume, transform: $transform, caption: $caption)';
}


}

/// @nodoc
abstract mixin class $VideoLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $VideoLayerCopyWith(VideoLayer value, $Res Function(VideoLayer) _then) = _$VideoLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, MediaSource source, Microseconds start, Microseconds duration, Microseconds sourceStart, Microseconds? sourceEnd, double speed, double volume, StudioTransform transform, String? caption
});


$MediaSourceCopyWith<$Res> get source;$StudioTransformCopyWith<$Res> get transform;

}
/// @nodoc
class _$VideoLayerCopyWithImpl<$Res>
    implements $VideoLayerCopyWith<$Res> {
  _$VideoLayerCopyWithImpl(this._self, this._then);

  final VideoLayer _self;
  final $Res Function(VideoLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? source = null,Object? start = null,Object? duration = null,Object? sourceStart = null,Object? sourceEnd = freezed,Object? speed = null,Object? volume = null,Object? transform = null,Object? caption = freezed,}) {
  return _then(VideoLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MediaSource,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,sourceStart: null == sourceStart ? _self.sourceStart : sourceStart // ignore: cast_nullable_to_non_nullable
as Microseconds,sourceEnd: freezed == sourceEnd ? _self.sourceEnd : sourceEnd // ignore: cast_nullable_to_non_nullable
as Microseconds?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as StudioTransform,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<$Res> get source {
  
  return $MediaSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<$Res> get transform {
  
  return $StudioTransformCopyWith<$Res>(_self.transform, (value) {
    return _then(_self.copyWith(transform: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ImageLayer extends StudioLayer {
  const ImageLayer({required this.id, required this.trackId, required this.source, required this.start, required this.duration, required this.transform, this.inAnimation = const Duration(milliseconds: 300), this.outAnimation = const Duration(milliseconds: 300), final  String? $type}): $type = $type ?? 'image',super._();
  factory ImageLayer.fromJson(Map<String, dynamic> json) => _$ImageLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  MediaSource source;
@override final  Microseconds start;
@override final  Microseconds duration;
 final  StudioTransform transform;
@JsonKey() final  Duration inAnimation;
@JsonKey() final  Duration outAnimation;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageLayerCopyWith<ImageLayer> get copyWith => _$ImageLayerCopyWithImpl<ImageLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.source, source) || other.source == source)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.transform, transform) || other.transform == transform)&&(identical(other.inAnimation, inAnimation) || other.inAnimation == inAnimation)&&(identical(other.outAnimation, outAnimation) || other.outAnimation == outAnimation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,source,start,duration,transform,inAnimation,outAnimation);

@override
String toString() {
  return 'StudioLayer.image(id: $id, trackId: $trackId, source: $source, start: $start, duration: $duration, transform: $transform, inAnimation: $inAnimation, outAnimation: $outAnimation)';
}


}

/// @nodoc
abstract mixin class $ImageLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $ImageLayerCopyWith(ImageLayer value, $Res Function(ImageLayer) _then) = _$ImageLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, MediaSource source, Microseconds start, Microseconds duration, StudioTransform transform, Duration inAnimation, Duration outAnimation
});


$MediaSourceCopyWith<$Res> get source;$StudioTransformCopyWith<$Res> get transform;

}
/// @nodoc
class _$ImageLayerCopyWithImpl<$Res>
    implements $ImageLayerCopyWith<$Res> {
  _$ImageLayerCopyWithImpl(this._self, this._then);

  final ImageLayer _self;
  final $Res Function(ImageLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? source = null,Object? start = null,Object? duration = null,Object? transform = null,Object? inAnimation = null,Object? outAnimation = null,}) {
  return _then(ImageLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MediaSource,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as StudioTransform,inAnimation: null == inAnimation ? _self.inAnimation : inAnimation // ignore: cast_nullable_to_non_nullable
as Duration,outAnimation: null == outAnimation ? _self.outAnimation : outAnimation // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<$Res> get source {
  
  return $MediaSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<$Res> get transform {
  
  return $StudioTransformCopyWith<$Res>(_self.transform, (value) {
    return _then(_self.copyWith(transform: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class TextLayer extends StudioLayer {
  const TextLayer({required this.id, required this.trackId, required this.text, required this.start, required this.duration, required this.transform, this.preset = StudioTextPreset.defaultPreset, final  List<String> hashtags = const [], final  List<String> mentions = const [], final  String? $type}): _hashtags = hashtags,_mentions = mentions,$type = $type ?? 'text',super._();
  factory TextLayer.fromJson(Map<String, dynamic> json) => _$TextLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  String text;
@override final  Microseconds start;
@override final  Microseconds duration;
 final  StudioTransform transform;
@JsonKey() final  StudioTextPreset preset;
 final  List<String> _hashtags;
@JsonKey() List<String> get hashtags {
  if (_hashtags is EqualUnmodifiableListView) return _hashtags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hashtags);
}

 final  List<String> _mentions;
@JsonKey() List<String> get mentions {
  if (_mentions is EqualUnmodifiableListView) return _mentions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mentions);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextLayerCopyWith<TextLayer> get copyWith => _$TextLayerCopyWithImpl<TextLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.text, text) || other.text == text)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.transform, transform) || other.transform == transform)&&(identical(other.preset, preset) || other.preset == preset)&&const DeepCollectionEquality().equals(other._hashtags, _hashtags)&&const DeepCollectionEquality().equals(other._mentions, _mentions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,text,start,duration,transform,preset,const DeepCollectionEquality().hash(_hashtags),const DeepCollectionEquality().hash(_mentions));

@override
String toString() {
  return 'StudioLayer.text(id: $id, trackId: $trackId, text: $text, start: $start, duration: $duration, transform: $transform, preset: $preset, hashtags: $hashtags, mentions: $mentions)';
}


}

/// @nodoc
abstract mixin class $TextLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $TextLayerCopyWith(TextLayer value, $Res Function(TextLayer) _then) = _$TextLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, String text, Microseconds start, Microseconds duration, StudioTransform transform, StudioTextPreset preset, List<String> hashtags, List<String> mentions
});


$StudioTransformCopyWith<$Res> get transform;$StudioTextPresetCopyWith<$Res> get preset;

}
/// @nodoc
class _$TextLayerCopyWithImpl<$Res>
    implements $TextLayerCopyWith<$Res> {
  _$TextLayerCopyWithImpl(this._self, this._then);

  final TextLayer _self;
  final $Res Function(TextLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? text = null,Object? start = null,Object? duration = null,Object? transform = null,Object? preset = null,Object? hashtags = null,Object? mentions = null,}) {
  return _then(TextLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as StudioTransform,preset: null == preset ? _self.preset : preset // ignore: cast_nullable_to_non_nullable
as StudioTextPreset,hashtags: null == hashtags ? _self._hashtags : hashtags // ignore: cast_nullable_to_non_nullable
as List<String>,mentions: null == mentions ? _self._mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<$Res> get transform {
  
  return $StudioTransformCopyWith<$Res>(_self.transform, (value) {
    return _then(_self.copyWith(transform: value));
  });
}/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTextPresetCopyWith<$Res> get preset {
  
  return $StudioTextPresetCopyWith<$Res>(_self.preset, (value) {
    return _then(_self.copyWith(preset: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class StickerLayer extends StudioLayer {
  const StickerLayer({required this.id, required this.trackId, required this.kind, required this.payload, required this.start, required this.duration, required this.transform, final  String? $type}): $type = $type ?? 'sticker',super._();
  factory StickerLayer.fromJson(Map<String, dynamic> json) => _$StickerLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  StickerKind kind;
 final  String payload;
@override final  Microseconds start;
@override final  Microseconds duration;
 final  StudioTransform transform;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StickerLayerCopyWith<StickerLayer> get copyWith => _$StickerLayerCopyWithImpl<StickerLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StickerLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StickerLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.payload, payload) || other.payload == payload)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.transform, transform) || other.transform == transform));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,kind,payload,start,duration,transform);

@override
String toString() {
  return 'StudioLayer.sticker(id: $id, trackId: $trackId, kind: $kind, payload: $payload, start: $start, duration: $duration, transform: $transform)';
}


}

/// @nodoc
abstract mixin class $StickerLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $StickerLayerCopyWith(StickerLayer value, $Res Function(StickerLayer) _then) = _$StickerLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, StickerKind kind, String payload, Microseconds start, Microseconds duration, StudioTransform transform
});


$StudioTransformCopyWith<$Res> get transform;

}
/// @nodoc
class _$StickerLayerCopyWithImpl<$Res>
    implements $StickerLayerCopyWith<$Res> {
  _$StickerLayerCopyWithImpl(this._self, this._then);

  final StickerLayer _self;
  final $Res Function(StickerLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? kind = null,Object? payload = null,Object? start = null,Object? duration = null,Object? transform = null,}) {
  return _then(StickerLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StickerKind,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as StudioTransform,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<$Res> get transform {
  
  return $StudioTransformCopyWith<$Res>(_self.transform, (value) {
    return _then(_self.copyWith(transform: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class EffectLayer extends StudioLayer {
  const EffectLayer({required this.id, required this.trackId, required this.effectId, required this.start, required this.duration, final  Map<String, dynamic> params = const {}, required this.transform, final  String? $type}): _params = params,$type = $type ?? 'effect',super._();
  factory EffectLayer.fromJson(Map<String, dynamic> json) => _$EffectLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  String effectId;
@override final  Microseconds start;
@override final  Microseconds duration;
 final  Map<String, dynamic> _params;
@JsonKey() Map<String, dynamic> get params {
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_params);
}

 final  StudioTransform transform;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EffectLayerCopyWith<EffectLayer> get copyWith => _$EffectLayerCopyWithImpl<EffectLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EffectLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EffectLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.effectId, effectId) || other.effectId == effectId)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&const DeepCollectionEquality().equals(other._params, _params)&&(identical(other.transform, transform) || other.transform == transform));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,effectId,start,duration,const DeepCollectionEquality().hash(_params),transform);

@override
String toString() {
  return 'StudioLayer.effect(id: $id, trackId: $trackId, effectId: $effectId, start: $start, duration: $duration, params: $params, transform: $transform)';
}


}

/// @nodoc
abstract mixin class $EffectLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $EffectLayerCopyWith(EffectLayer value, $Res Function(EffectLayer) _then) = _$EffectLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, String effectId, Microseconds start, Microseconds duration, Map<String, dynamic> params, StudioTransform transform
});


$StudioTransformCopyWith<$Res> get transform;

}
/// @nodoc
class _$EffectLayerCopyWithImpl<$Res>
    implements $EffectLayerCopyWith<$Res> {
  _$EffectLayerCopyWithImpl(this._self, this._then);

  final EffectLayer _self;
  final $Res Function(EffectLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? effectId = null,Object? start = null,Object? duration = null,Object? params = null,Object? transform = null,}) {
  return _then(EffectLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,effectId: null == effectId ? _self.effectId : effectId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,params: null == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as StudioTransform,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<$Res> get transform {
  
  return $StudioTransformCopyWith<$Res>(_self.transform, (value) {
    return _then(_self.copyWith(transform: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class AudioLayer extends StudioLayer {
  const AudioLayer({required this.id, required this.trackId, required this.source, required this.start, required this.duration, this.sourceStart = 0, this.volume = 1.0, this.speed = 1.0, this.loop = false, this.fadeInMs = 0, this.fadeOutMs = 0, final  String? $type}): $type = $type ?? 'audio',super._();
  factory AudioLayer.fromJson(Map<String, dynamic> json) => _$AudioLayerFromJson(json);

@override final  StudioId id;
@override final  StudioId trackId;
 final  MediaSource source;
@override final  Microseconds start;
@override final  Microseconds duration;
@JsonKey() final  Microseconds sourceStart;
@JsonKey() final  double volume;
@JsonKey() final  double speed;
@JsonKey() final  bool loop;
@JsonKey() final  int fadeInMs;
@JsonKey() final  int fadeOutMs;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioLayerCopyWith<AudioLayer> get copyWith => _$AudioLayerCopyWithImpl<AudioLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioLayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.trackId, trackId) || other.trackId == trackId)&&(identical(other.source, source) || other.source == source)&&(identical(other.start, start) || other.start == start)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.sourceStart, sourceStart) || other.sourceStart == sourceStart)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.loop, loop) || other.loop == loop)&&(identical(other.fadeInMs, fadeInMs) || other.fadeInMs == fadeInMs)&&(identical(other.fadeOutMs, fadeOutMs) || other.fadeOutMs == fadeOutMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trackId,source,start,duration,sourceStart,volume,speed,loop,fadeInMs,fadeOutMs);

@override
String toString() {
  return 'StudioLayer.audio(id: $id, trackId: $trackId, source: $source, start: $start, duration: $duration, sourceStart: $sourceStart, volume: $volume, speed: $speed, loop: $loop, fadeInMs: $fadeInMs, fadeOutMs: $fadeOutMs)';
}


}

/// @nodoc
abstract mixin class $AudioLayerCopyWith<$Res> implements $StudioLayerCopyWith<$Res> {
  factory $AudioLayerCopyWith(AudioLayer value, $Res Function(AudioLayer) _then) = _$AudioLayerCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, StudioId trackId, MediaSource source, Microseconds start, Microseconds duration, Microseconds sourceStart, double volume, double speed, bool loop, int fadeInMs, int fadeOutMs
});


$MediaSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$AudioLayerCopyWithImpl<$Res>
    implements $AudioLayerCopyWith<$Res> {
  _$AudioLayerCopyWithImpl(this._self, this._then);

  final AudioLayer _self;
  final $Res Function(AudioLayer) _then;

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trackId = null,Object? source = null,Object? start = null,Object? duration = null,Object? sourceStart = null,Object? volume = null,Object? speed = null,Object? loop = null,Object? fadeInMs = null,Object? fadeOutMs = null,}) {
  return _then(AudioLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,trackId: null == trackId ? _self.trackId : trackId // ignore: cast_nullable_to_non_nullable
as StudioId,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as MediaSource,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as Microseconds,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,sourceStart: null == sourceStart ? _self.sourceStart : sourceStart // ignore: cast_nullable_to_non_nullable
as Microseconds,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,fadeInMs: null == fadeInMs ? _self.fadeInMs : fadeInMs // ignore: cast_nullable_to_non_nullable
as int,fadeOutMs: null == fadeOutMs ? _self.fadeOutMs : fadeOutMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of StudioLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<$Res> get source {
  
  return $MediaSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// @nodoc
mixin _$StudioTextPreset {

 double get fontSize;@ColorConverter() Color get color;@ColorConverter() Color get strokeColor; double get strokeWidth;@ColorConverter() Color? get backgroundColor;@TextAlignConverter() TextAlign get align; String get fontFamily;@FontWeightConverter() FontWeight get fontWeight; double get height;@JsonKey(ignore: true) List<Shadow>? get shadows; TextAnimationKind get animation;
/// Create a copy of StudioTextPreset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioTextPresetCopyWith<StudioTextPreset> get copyWith => _$StudioTextPresetCopyWithImpl<StudioTextPreset>(this as StudioTextPreset, _$identity);

  /// Serializes this StudioTextPreset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioTextPreset&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.color, color) || other.color == color)&&(identical(other.strokeColor, strokeColor) || other.strokeColor == strokeColor)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.align, align) || other.align == align)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.fontWeight, fontWeight) || other.fontWeight == fontWeight)&&(identical(other.height, height) || other.height == height)&&const DeepCollectionEquality().equals(other.shadows, shadows)&&(identical(other.animation, animation) || other.animation == animation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fontSize,color,strokeColor,strokeWidth,backgroundColor,align,fontFamily,fontWeight,height,const DeepCollectionEquality().hash(shadows),animation);

@override
String toString() {
  return 'StudioTextPreset(fontSize: $fontSize, color: $color, strokeColor: $strokeColor, strokeWidth: $strokeWidth, backgroundColor: $backgroundColor, align: $align, fontFamily: $fontFamily, fontWeight: $fontWeight, height: $height, shadows: $shadows, animation: $animation)';
}


}

/// @nodoc
abstract mixin class $StudioTextPresetCopyWith<$Res>  {
  factory $StudioTextPresetCopyWith(StudioTextPreset value, $Res Function(StudioTextPreset) _then) = _$StudioTextPresetCopyWithImpl;
@useResult
$Res call({
 double fontSize,@ColorConverter() Color color,@ColorConverter() Color strokeColor, double strokeWidth,@ColorConverter() Color? backgroundColor,@TextAlignConverter() TextAlign align, String fontFamily,@FontWeightConverter() FontWeight fontWeight, double height,@JsonKey(ignore: true) List<Shadow>? shadows, TextAnimationKind animation
});




}
/// @nodoc
class _$StudioTextPresetCopyWithImpl<$Res>
    implements $StudioTextPresetCopyWith<$Res> {
  _$StudioTextPresetCopyWithImpl(this._self, this._then);

  final StudioTextPreset _self;
  final $Res Function(StudioTextPreset) _then;

/// Create a copy of StudioTextPreset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fontSize = null,Object? color = null,Object? strokeColor = null,Object? strokeWidth = null,Object? backgroundColor = freezed,Object? align = null,Object? fontFamily = null,Object? fontWeight = null,Object? height = null,Object? shadows = freezed,Object? animation = null,}) {
  return _then(_self.copyWith(
fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color,strokeColor: null == strokeColor ? _self.strokeColor : strokeColor // ignore: cast_nullable_to_non_nullable
as Color,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,backgroundColor: freezed == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as Color?,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as TextAlign,fontFamily: null == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String,fontWeight: null == fontWeight ? _self.fontWeight : fontWeight // ignore: cast_nullable_to_non_nullable
as FontWeight,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,shadows: freezed == shadows ? _self.shadows : shadows // ignore: cast_nullable_to_non_nullable
as List<Shadow>?,animation: null == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as TextAnimationKind,
  ));
}

}


/// Adds pattern-matching-related methods to [StudioTextPreset].
extension StudioTextPresetPatterns on StudioTextPreset {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioTextPreset value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioTextPreset() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioTextPreset value)  $default,){
final _that = this;
switch (_that) {
case _StudioTextPreset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioTextPreset value)?  $default,){
final _that = this;
switch (_that) {
case _StudioTextPreset() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double fontSize, @ColorConverter()  Color color, @ColorConverter()  Color strokeColor,  double strokeWidth, @ColorConverter()  Color? backgroundColor, @TextAlignConverter()  TextAlign align,  String fontFamily, @FontWeightConverter()  FontWeight fontWeight,  double height, @JsonKey(ignore: true)  List<Shadow>? shadows,  TextAnimationKind animation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioTextPreset() when $default != null:
return $default(_that.fontSize,_that.color,_that.strokeColor,_that.strokeWidth,_that.backgroundColor,_that.align,_that.fontFamily,_that.fontWeight,_that.height,_that.shadows,_that.animation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double fontSize, @ColorConverter()  Color color, @ColorConverter()  Color strokeColor,  double strokeWidth, @ColorConverter()  Color? backgroundColor, @TextAlignConverter()  TextAlign align,  String fontFamily, @FontWeightConverter()  FontWeight fontWeight,  double height, @JsonKey(ignore: true)  List<Shadow>? shadows,  TextAnimationKind animation)  $default,) {final _that = this;
switch (_that) {
case _StudioTextPreset():
return $default(_that.fontSize,_that.color,_that.strokeColor,_that.strokeWidth,_that.backgroundColor,_that.align,_that.fontFamily,_that.fontWeight,_that.height,_that.shadows,_that.animation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double fontSize, @ColorConverter()  Color color, @ColorConverter()  Color strokeColor,  double strokeWidth, @ColorConverter()  Color? backgroundColor, @TextAlignConverter()  TextAlign align,  String fontFamily, @FontWeightConverter()  FontWeight fontWeight,  double height, @JsonKey(ignore: true)  List<Shadow>? shadows,  TextAnimationKind animation)?  $default,) {final _that = this;
switch (_that) {
case _StudioTextPreset() when $default != null:
return $default(_that.fontSize,_that.color,_that.strokeColor,_that.strokeWidth,_that.backgroundColor,_that.align,_that.fontFamily,_that.fontWeight,_that.height,_that.shadows,_that.animation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudioTextPreset extends StudioTextPreset {
  const _StudioTextPreset({this.fontSize = 48, @ColorConverter() this.color = const Color(0xFFFFFFFF), @ColorConverter() this.strokeColor = const Color(0xFF0B0F14), this.strokeWidth = 2.0, @ColorConverter() this.backgroundColor = null, @TextAlignConverter() this.align = TextAlign.center, this.fontFamily = 'Inter', @FontWeightConverter() this.fontWeight = FontWeight.w700, this.height = 1.2, @JsonKey(ignore: true) final  List<Shadow>? shadows = null, this.animation = TextAnimationKind.none}): _shadows = shadows,super._();
  factory _StudioTextPreset.fromJson(Map<String, dynamic> json) => _$StudioTextPresetFromJson(json);

@override@JsonKey() final  double fontSize;
@override@JsonKey()@ColorConverter() final  Color color;
@override@JsonKey()@ColorConverter() final  Color strokeColor;
@override@JsonKey() final  double strokeWidth;
@override@JsonKey()@ColorConverter() final  Color? backgroundColor;
@override@JsonKey()@TextAlignConverter() final  TextAlign align;
@override@JsonKey() final  String fontFamily;
@override@JsonKey()@FontWeightConverter() final  FontWeight fontWeight;
@override@JsonKey() final  double height;
 final  List<Shadow>? _shadows;
@override@JsonKey(ignore: true) List<Shadow>? get shadows {
  final value = _shadows;
  if (value == null) return null;
  if (_shadows is EqualUnmodifiableListView) return _shadows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey() final  TextAnimationKind animation;

/// Create a copy of StudioTextPreset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioTextPresetCopyWith<_StudioTextPreset> get copyWith => __$StudioTextPresetCopyWithImpl<_StudioTextPreset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudioTextPresetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioTextPreset&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.color, color) || other.color == color)&&(identical(other.strokeColor, strokeColor) || other.strokeColor == strokeColor)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.align, align) || other.align == align)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.fontWeight, fontWeight) || other.fontWeight == fontWeight)&&(identical(other.height, height) || other.height == height)&&const DeepCollectionEquality().equals(other._shadows, _shadows)&&(identical(other.animation, animation) || other.animation == animation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fontSize,color,strokeColor,strokeWidth,backgroundColor,align,fontFamily,fontWeight,height,const DeepCollectionEquality().hash(_shadows),animation);

@override
String toString() {
  return 'StudioTextPreset(fontSize: $fontSize, color: $color, strokeColor: $strokeColor, strokeWidth: $strokeWidth, backgroundColor: $backgroundColor, align: $align, fontFamily: $fontFamily, fontWeight: $fontWeight, height: $height, shadows: $shadows, animation: $animation)';
}


}

/// @nodoc
abstract mixin class _$StudioTextPresetCopyWith<$Res> implements $StudioTextPresetCopyWith<$Res> {
  factory _$StudioTextPresetCopyWith(_StudioTextPreset value, $Res Function(_StudioTextPreset) _then) = __$StudioTextPresetCopyWithImpl;
@override @useResult
$Res call({
 double fontSize,@ColorConverter() Color color,@ColorConverter() Color strokeColor, double strokeWidth,@ColorConverter() Color? backgroundColor,@TextAlignConverter() TextAlign align, String fontFamily,@FontWeightConverter() FontWeight fontWeight, double height,@JsonKey(ignore: true) List<Shadow>? shadows, TextAnimationKind animation
});




}
/// @nodoc
class __$StudioTextPresetCopyWithImpl<$Res>
    implements _$StudioTextPresetCopyWith<$Res> {
  __$StudioTextPresetCopyWithImpl(this._self, this._then);

  final _StudioTextPreset _self;
  final $Res Function(_StudioTextPreset) _then;

/// Create a copy of StudioTextPreset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fontSize = null,Object? color = null,Object? strokeColor = null,Object? strokeWidth = null,Object? backgroundColor = freezed,Object? align = null,Object? fontFamily = null,Object? fontWeight = null,Object? height = null,Object? shadows = freezed,Object? animation = null,}) {
  return _then(_StudioTextPreset(
fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color,strokeColor: null == strokeColor ? _self.strokeColor : strokeColor // ignore: cast_nullable_to_non_nullable
as Color,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,backgroundColor: freezed == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as Color?,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as TextAlign,fontFamily: null == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String,fontWeight: null == fontWeight ? _self.fontWeight : fontWeight // ignore: cast_nullable_to_non_nullable
as FontWeight,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,shadows: freezed == shadows ? _self._shadows : shadows // ignore: cast_nullable_to_non_nullable
as List<Shadow>?,animation: null == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as TextAnimationKind,
  ));
}


}

// dart format on
