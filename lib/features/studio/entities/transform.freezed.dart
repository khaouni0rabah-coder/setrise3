// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transform.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudioTransform {

@OffsetConverter() Offset get position; double get scale; double get rotationDegrees;@OffsetConverter() Offset get anchor; double get opacity; bool get flipX; bool get flipY; BlendMode? get blendMode;
/// Create a copy of StudioTransform
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioTransformCopyWith<StudioTransform> get copyWith => _$StudioTransformCopyWithImpl<StudioTransform>(this as StudioTransform, _$identity);

  /// Serializes this StudioTransform to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioTransform&&(identical(other.position, position) || other.position == position)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDegrees, rotationDegrees) || other.rotationDegrees == rotationDegrees)&&(identical(other.anchor, anchor) || other.anchor == anchor)&&(identical(other.opacity, opacity) || other.opacity == opacity)&&(identical(other.flipX, flipX) || other.flipX == flipX)&&(identical(other.flipY, flipY) || other.flipY == flipY)&&(identical(other.blendMode, blendMode) || other.blendMode == blendMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,position,scale,rotationDegrees,anchor,opacity,flipX,flipY,blendMode);

@override
String toString() {
  return 'StudioTransform(position: $position, scale: $scale, rotationDegrees: $rotationDegrees, anchor: $anchor, opacity: $opacity, flipX: $flipX, flipY: $flipY, blendMode: $blendMode)';
}


}

/// @nodoc
abstract mixin class $StudioTransformCopyWith<$Res>  {
  factory $StudioTransformCopyWith(StudioTransform value, $Res Function(StudioTransform) _then) = _$StudioTransformCopyWithImpl;
@useResult
$Res call({
@OffsetConverter() Offset position, double scale, double rotationDegrees,@OffsetConverter() Offset anchor, double opacity, bool flipX, bool flipY, BlendMode? blendMode
});




}
/// @nodoc
class _$StudioTransformCopyWithImpl<$Res>
    implements $StudioTransformCopyWith<$Res> {
  _$StudioTransformCopyWithImpl(this._self, this._then);

  final StudioTransform _self;
  final $Res Function(StudioTransform) _then;

/// Create a copy of StudioTransform
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? position = null,Object? scale = null,Object? rotationDegrees = null,Object? anchor = null,Object? opacity = null,Object? flipX = null,Object? flipY = null,Object? blendMode = freezed,}) {
  return _then(_self.copyWith(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Offset,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double,rotationDegrees: null == rotationDegrees ? _self.rotationDegrees : rotationDegrees // ignore: cast_nullable_to_non_nullable
as double,anchor: null == anchor ? _self.anchor : anchor // ignore: cast_nullable_to_non_nullable
as Offset,opacity: null == opacity ? _self.opacity : opacity // ignore: cast_nullable_to_non_nullable
as double,flipX: null == flipX ? _self.flipX : flipX // ignore: cast_nullable_to_non_nullable
as bool,flipY: null == flipY ? _self.flipY : flipY // ignore: cast_nullable_to_non_nullable
as bool,blendMode: freezed == blendMode ? _self.blendMode : blendMode // ignore: cast_nullable_to_non_nullable
as BlendMode?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudioTransform].
extension StudioTransformPatterns on StudioTransform {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioTransform value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioTransform() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioTransform value)  $default,){
final _that = this;
switch (_that) {
case _StudioTransform():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioTransform value)?  $default,){
final _that = this;
switch (_that) {
case _StudioTransform() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@OffsetConverter()  Offset position,  double scale,  double rotationDegrees, @OffsetConverter()  Offset anchor,  double opacity,  bool flipX,  bool flipY,  BlendMode? blendMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioTransform() when $default != null:
return $default(_that.position,_that.scale,_that.rotationDegrees,_that.anchor,_that.opacity,_that.flipX,_that.flipY,_that.blendMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@OffsetConverter()  Offset position,  double scale,  double rotationDegrees, @OffsetConverter()  Offset anchor,  double opacity,  bool flipX,  bool flipY,  BlendMode? blendMode)  $default,) {final _that = this;
switch (_that) {
case _StudioTransform():
return $default(_that.position,_that.scale,_that.rotationDegrees,_that.anchor,_that.opacity,_that.flipX,_that.flipY,_that.blendMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@OffsetConverter()  Offset position,  double scale,  double rotationDegrees, @OffsetConverter()  Offset anchor,  double opacity,  bool flipX,  bool flipY,  BlendMode? blendMode)?  $default,) {final _that = this;
switch (_that) {
case _StudioTransform() when $default != null:
return $default(_that.position,_that.scale,_that.rotationDegrees,_that.anchor,_that.opacity,_that.flipX,_that.flipY,_that.blendMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudioTransform extends StudioTransform {
  const _StudioTransform({@OffsetConverter() this.position = const Offset(0.5, 0.5), this.scale = 1.0, this.rotationDegrees = 0.0, @OffsetConverter() this.anchor = const Offset(0.5, 0.5), this.opacity = 1.0, this.flipX = false, this.flipY = false, this.blendMode = null}): super._();
  factory _StudioTransform.fromJson(Map<String, dynamic> json) => _$StudioTransformFromJson(json);

@override@JsonKey()@OffsetConverter() final  Offset position;
@override@JsonKey() final  double scale;
@override@JsonKey() final  double rotationDegrees;
@override@JsonKey()@OffsetConverter() final  Offset anchor;
@override@JsonKey() final  double opacity;
@override@JsonKey() final  bool flipX;
@override@JsonKey() final  bool flipY;
@override@JsonKey() final  BlendMode? blendMode;

/// Create a copy of StudioTransform
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioTransformCopyWith<_StudioTransform> get copyWith => __$StudioTransformCopyWithImpl<_StudioTransform>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudioTransformToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioTransform&&(identical(other.position, position) || other.position == position)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.rotationDegrees, rotationDegrees) || other.rotationDegrees == rotationDegrees)&&(identical(other.anchor, anchor) || other.anchor == anchor)&&(identical(other.opacity, opacity) || other.opacity == opacity)&&(identical(other.flipX, flipX) || other.flipX == flipX)&&(identical(other.flipY, flipY) || other.flipY == flipY)&&(identical(other.blendMode, blendMode) || other.blendMode == blendMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,position,scale,rotationDegrees,anchor,opacity,flipX,flipY,blendMode);

@override
String toString() {
  return 'StudioTransform(position: $position, scale: $scale, rotationDegrees: $rotationDegrees, anchor: $anchor, opacity: $opacity, flipX: $flipX, flipY: $flipY, blendMode: $blendMode)';
}


}

/// @nodoc
abstract mixin class _$StudioTransformCopyWith<$Res> implements $StudioTransformCopyWith<$Res> {
  factory _$StudioTransformCopyWith(_StudioTransform value, $Res Function(_StudioTransform) _then) = __$StudioTransformCopyWithImpl;
@override @useResult
$Res call({
@OffsetConverter() Offset position, double scale, double rotationDegrees,@OffsetConverter() Offset anchor, double opacity, bool flipX, bool flipY, BlendMode? blendMode
});




}
/// @nodoc
class __$StudioTransformCopyWithImpl<$Res>
    implements _$StudioTransformCopyWith<$Res> {
  __$StudioTransformCopyWithImpl(this._self, this._then);

  final _StudioTransform _self;
  final $Res Function(_StudioTransform) _then;

/// Create a copy of StudioTransform
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? position = null,Object? scale = null,Object? rotationDegrees = null,Object? anchor = null,Object? opacity = null,Object? flipX = null,Object? flipY = null,Object? blendMode = freezed,}) {
  return _then(_StudioTransform(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as Offset,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double,rotationDegrees: null == rotationDegrees ? _self.rotationDegrees : rotationDegrees // ignore: cast_nullable_to_non_nullable
as double,anchor: null == anchor ? _self.anchor : anchor // ignore: cast_nullable_to_non_nullable
as Offset,opacity: null == opacity ? _self.opacity : opacity // ignore: cast_nullable_to_non_nullable
as double,flipX: null == flipX ? _self.flipX : flipX // ignore: cast_nullable_to_non_nullable
as bool,flipY: null == flipY ? _self.flipY : flipY // ignore: cast_nullable_to_non_nullable
as bool,blendMode: freezed == blendMode ? _self.blendMode : blendMode // ignore: cast_nullable_to_non_nullable
as BlendMode?,
  ));
}


}

// dart format on
