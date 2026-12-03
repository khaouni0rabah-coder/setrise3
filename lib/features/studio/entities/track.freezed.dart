// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudioTrack {

 StudioId get id; TrackKind get kind; String get name; bool get enabled; double get volume; double get opacity; bool get locked; bool get hidden; int get z; List<StudioId> get layerIds;
/// Create a copy of StudioTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioTrackCopyWith<StudioTrack> get copyWith => _$StudioTrackCopyWithImpl<StudioTrack>(this as StudioTrack, _$identity);

  /// Serializes this StudioTrack to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioTrack&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.opacity, opacity) || other.opacity == opacity)&&(identical(other.locked, locked) || other.locked == locked)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.z, z) || other.z == z)&&const DeepCollectionEquality().equals(other.layerIds, layerIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,name,enabled,volume,opacity,locked,hidden,z,const DeepCollectionEquality().hash(layerIds));

@override
String toString() {
  return 'StudioTrack(id: $id, kind: $kind, name: $name, enabled: $enabled, volume: $volume, opacity: $opacity, locked: $locked, hidden: $hidden, z: $z, layerIds: $layerIds)';
}


}

/// @nodoc
abstract mixin class $StudioTrackCopyWith<$Res>  {
  factory $StudioTrackCopyWith(StudioTrack value, $Res Function(StudioTrack) _then) = _$StudioTrackCopyWithImpl;
@useResult
$Res call({
 StudioId id, TrackKind kind, String name, bool enabled, double volume, double opacity, bool locked, bool hidden, int z, List<StudioId> layerIds
});




}
/// @nodoc
class _$StudioTrackCopyWithImpl<$Res>
    implements $StudioTrackCopyWith<$Res> {
  _$StudioTrackCopyWithImpl(this._self, this._then);

  final StudioTrack _self;
  final $Res Function(StudioTrack) _then;

/// Create a copy of StudioTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? name = null,Object? enabled = null,Object? volume = null,Object? opacity = null,Object? locked = null,Object? hidden = null,Object? z = null,Object? layerIds = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TrackKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,opacity: null == opacity ? _self.opacity : opacity // ignore: cast_nullable_to_non_nullable
as double,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,z: null == z ? _self.z : z // ignore: cast_nullable_to_non_nullable
as int,layerIds: null == layerIds ? _self.layerIds : layerIds // ignore: cast_nullable_to_non_nullable
as List<StudioId>,
  ));
}

}


/// Adds pattern-matching-related methods to [StudioTrack].
extension StudioTrackPatterns on StudioTrack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioTrack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioTrack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioTrack value)  $default,){
final _that = this;
switch (_that) {
case _StudioTrack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioTrack value)?  $default,){
final _that = this;
switch (_that) {
case _StudioTrack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StudioId id,  TrackKind kind,  String name,  bool enabled,  double volume,  double opacity,  bool locked,  bool hidden,  int z,  List<StudioId> layerIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioTrack() when $default != null:
return $default(_that.id,_that.kind,_that.name,_that.enabled,_that.volume,_that.opacity,_that.locked,_that.hidden,_that.z,_that.layerIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StudioId id,  TrackKind kind,  String name,  bool enabled,  double volume,  double opacity,  bool locked,  bool hidden,  int z,  List<StudioId> layerIds)  $default,) {final _that = this;
switch (_that) {
case _StudioTrack():
return $default(_that.id,_that.kind,_that.name,_that.enabled,_that.volume,_that.opacity,_that.locked,_that.hidden,_that.z,_that.layerIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StudioId id,  TrackKind kind,  String name,  bool enabled,  double volume,  double opacity,  bool locked,  bool hidden,  int z,  List<StudioId> layerIds)?  $default,) {final _that = this;
switch (_that) {
case _StudioTrack() when $default != null:
return $default(_that.id,_that.kind,_that.name,_that.enabled,_that.volume,_that.opacity,_that.locked,_that.hidden,_that.z,_that.layerIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudioTrack extends StudioTrack {
  const _StudioTrack({required this.id, required this.kind, this.name = 'Track', this.enabled = true, this.volume = 1.0, this.opacity = 1.0, this.locked = false, this.hidden = false, required this.z, final  List<StudioId> layerIds = const []}): _layerIds = layerIds,super._();
  factory _StudioTrack.fromJson(Map<String, dynamic> json) => _$StudioTrackFromJson(json);

@override final  StudioId id;
@override final  TrackKind kind;
@override@JsonKey() final  String name;
@override@JsonKey() final  bool enabled;
@override@JsonKey() final  double volume;
@override@JsonKey() final  double opacity;
@override@JsonKey() final  bool locked;
@override@JsonKey() final  bool hidden;
@override final  int z;
 final  List<StudioId> _layerIds;
@override@JsonKey() List<StudioId> get layerIds {
  if (_layerIds is EqualUnmodifiableListView) return _layerIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_layerIds);
}


/// Create a copy of StudioTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioTrackCopyWith<_StudioTrack> get copyWith => __$StudioTrackCopyWithImpl<_StudioTrack>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudioTrackToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioTrack&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.opacity, opacity) || other.opacity == opacity)&&(identical(other.locked, locked) || other.locked == locked)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&(identical(other.z, z) || other.z == z)&&const DeepCollectionEquality().equals(other._layerIds, _layerIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,name,enabled,volume,opacity,locked,hidden,z,const DeepCollectionEquality().hash(_layerIds));

@override
String toString() {
  return 'StudioTrack(id: $id, kind: $kind, name: $name, enabled: $enabled, volume: $volume, opacity: $opacity, locked: $locked, hidden: $hidden, z: $z, layerIds: $layerIds)';
}


}

/// @nodoc
abstract mixin class _$StudioTrackCopyWith<$Res> implements $StudioTrackCopyWith<$Res> {
  factory _$StudioTrackCopyWith(_StudioTrack value, $Res Function(_StudioTrack) _then) = __$StudioTrackCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, TrackKind kind, String name, bool enabled, double volume, double opacity, bool locked, bool hidden, int z, List<StudioId> layerIds
});




}
/// @nodoc
class __$StudioTrackCopyWithImpl<$Res>
    implements _$StudioTrackCopyWith<$Res> {
  __$StudioTrackCopyWithImpl(this._self, this._then);

  final _StudioTrack _self;
  final $Res Function(_StudioTrack) _then;

/// Create a copy of StudioTrack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? name = null,Object? enabled = null,Object? volume = null,Object? opacity = null,Object? locked = null,Object? hidden = null,Object? z = null,Object? layerIds = null,}) {
  return _then(_StudioTrack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TrackKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as double,opacity: null == opacity ? _self.opacity : opacity // ignore: cast_nullable_to_non_nullable
as double,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,z: null == z ? _self.z : z // ignore: cast_nullable_to_non_nullable
as int,layerIds: null == layerIds ? _self._layerIds : layerIds // ignore: cast_nullable_to_non_nullable
as List<StudioId>,
  ));
}


}

// dart format on
