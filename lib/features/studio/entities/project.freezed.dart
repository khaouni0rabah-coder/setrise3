// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudioProject {

 StudioId get id; String get name; AspectRatioPreset get aspectRatio; int get targetHeight; int get fps; StudioId? get masterAudioTrackId; List<StudioTrack> get tracks; List<StudioLayer> get layers; List<MediaSource> get sources; Microseconds? get duration; ProjectStage get stage; DateTime get createdAt; DateTime get updatedAt; String? get coverPath; Map<String, dynamic> get metadata;
/// Create a copy of StudioProject
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudioProjectCopyWith<StudioProject> get copyWith => _$StudioProjectCopyWithImpl<StudioProject>(this as StudioProject, _$identity);

  /// Serializes this StudioProject to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudioProject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.targetHeight, targetHeight) || other.targetHeight == targetHeight)&&(identical(other.fps, fps) || other.fps == fps)&&(identical(other.masterAudioTrackId, masterAudioTrackId) || other.masterAudioTrackId == masterAudioTrackId)&&const DeepCollectionEquality().equals(other.tracks, tracks)&&const DeepCollectionEquality().equals(other.layers, layers)&&const DeepCollectionEquality().equals(other.sources, sources)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.coverPath, coverPath) || other.coverPath == coverPath)&&const DeepCollectionEquality().equals(other.metadata, metadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,aspectRatio,targetHeight,fps,masterAudioTrackId,const DeepCollectionEquality().hash(tracks),const DeepCollectionEquality().hash(layers),const DeepCollectionEquality().hash(sources),duration,stage,createdAt,updatedAt,coverPath,const DeepCollectionEquality().hash(metadata));

@override
String toString() {
  return 'StudioProject(id: $id, name: $name, aspectRatio: $aspectRatio, targetHeight: $targetHeight, fps: $fps, masterAudioTrackId: $masterAudioTrackId, tracks: $tracks, layers: $layers, sources: $sources, duration: $duration, stage: $stage, createdAt: $createdAt, updatedAt: $updatedAt, coverPath: $coverPath, metadata: $metadata)';
}


}

/// @nodoc
abstract mixin class $StudioProjectCopyWith<$Res>  {
  factory $StudioProjectCopyWith(StudioProject value, $Res Function(StudioProject) _then) = _$StudioProjectCopyWithImpl;
@useResult
$Res call({
 StudioId id, String name, AspectRatioPreset aspectRatio, int targetHeight, int fps, StudioId? masterAudioTrackId, List<StudioTrack> tracks, List<StudioLayer> layers, List<MediaSource> sources, Microseconds? duration, ProjectStage stage, DateTime createdAt, DateTime updatedAt, String? coverPath, Map<String, dynamic> metadata
});




}
/// @nodoc
class _$StudioProjectCopyWithImpl<$Res>
    implements $StudioProjectCopyWith<$Res> {
  _$StudioProjectCopyWithImpl(this._self, this._then);

  final StudioProject _self;
  final $Res Function(StudioProject) _then;

/// Create a copy of StudioProject
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? aspectRatio = null,Object? targetHeight = null,Object? fps = null,Object? masterAudioTrackId = freezed,Object? tracks = null,Object? layers = null,Object? sources = null,Object? duration = freezed,Object? stage = null,Object? createdAt = null,Object? updatedAt = null,Object? coverPath = freezed,Object? metadata = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as AspectRatioPreset,targetHeight: null == targetHeight ? _self.targetHeight : targetHeight // ignore: cast_nullable_to_non_nullable
as int,fps: null == fps ? _self.fps : fps // ignore: cast_nullable_to_non_nullable
as int,masterAudioTrackId: freezed == masterAudioTrackId ? _self.masterAudioTrackId : masterAudioTrackId // ignore: cast_nullable_to_non_nullable
as StudioId?,tracks: null == tracks ? _self.tracks : tracks // ignore: cast_nullable_to_non_nullable
as List<StudioTrack>,layers: null == layers ? _self.layers : layers // ignore: cast_nullable_to_non_nullable
as List<StudioLayer>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<MediaSource>,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds?,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ProjectStage,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,metadata: null == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [StudioProject].
extension StudioProjectPatterns on StudioProject {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudioProject value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudioProject() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudioProject value)  $default,){
final _that = this;
switch (_that) {
case _StudioProject():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudioProject value)?  $default,){
final _that = this;
switch (_that) {
case _StudioProject() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StudioId id,  String name,  AspectRatioPreset aspectRatio,  int targetHeight,  int fps,  StudioId? masterAudioTrackId,  List<StudioTrack> tracks,  List<StudioLayer> layers,  List<MediaSource> sources,  Microseconds? duration,  ProjectStage stage,  DateTime createdAt,  DateTime updatedAt,  String? coverPath,  Map<String, dynamic> metadata)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudioProject() when $default != null:
return $default(_that.id,_that.name,_that.aspectRatio,_that.targetHeight,_that.fps,_that.masterAudioTrackId,_that.tracks,_that.layers,_that.sources,_that.duration,_that.stage,_that.createdAt,_that.updatedAt,_that.coverPath,_that.metadata);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StudioId id,  String name,  AspectRatioPreset aspectRatio,  int targetHeight,  int fps,  StudioId? masterAudioTrackId,  List<StudioTrack> tracks,  List<StudioLayer> layers,  List<MediaSource> sources,  Microseconds? duration,  ProjectStage stage,  DateTime createdAt,  DateTime updatedAt,  String? coverPath,  Map<String, dynamic> metadata)  $default,) {final _that = this;
switch (_that) {
case _StudioProject():
return $default(_that.id,_that.name,_that.aspectRatio,_that.targetHeight,_that.fps,_that.masterAudioTrackId,_that.tracks,_that.layers,_that.sources,_that.duration,_that.stage,_that.createdAt,_that.updatedAt,_that.coverPath,_that.metadata);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StudioId id,  String name,  AspectRatioPreset aspectRatio,  int targetHeight,  int fps,  StudioId? masterAudioTrackId,  List<StudioTrack> tracks,  List<StudioLayer> layers,  List<MediaSource> sources,  Microseconds? duration,  ProjectStage stage,  DateTime createdAt,  DateTime updatedAt,  String? coverPath,  Map<String, dynamic> metadata)?  $default,) {final _that = this;
switch (_that) {
case _StudioProject() when $default != null:
return $default(_that.id,_that.name,_that.aspectRatio,_that.targetHeight,_that.fps,_that.masterAudioTrackId,_that.tracks,_that.layers,_that.sources,_that.duration,_that.stage,_that.createdAt,_that.updatedAt,_that.coverPath,_that.metadata);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudioProject extends StudioProject {
  const _StudioProject({required this.id, this.name = 'Untitled', this.aspectRatio = AspectRatioPreset.vertical9x16, this.targetHeight = 1080, this.fps = 30, this.masterAudioTrackId, final  List<StudioTrack> tracks = const [], final  List<StudioLayer> layers = const [], final  List<MediaSource> sources = const [], this.duration, this.stage = ProjectStage.draft, required this.createdAt, required this.updatedAt, this.coverPath, final  Map<String, dynamic> metadata = const {}}): _tracks = tracks,_layers = layers,_sources = sources,_metadata = metadata,super._();
  factory _StudioProject.fromJson(Map<String, dynamic> json) => _$StudioProjectFromJson(json);

@override final  StudioId id;
@override@JsonKey() final  String name;
@override@JsonKey() final  AspectRatioPreset aspectRatio;
@override@JsonKey() final  int targetHeight;
@override@JsonKey() final  int fps;
@override final  StudioId? masterAudioTrackId;
 final  List<StudioTrack> _tracks;
@override@JsonKey() List<StudioTrack> get tracks {
  if (_tracks is EqualUnmodifiableListView) return _tracks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tracks);
}

 final  List<StudioLayer> _layers;
@override@JsonKey() List<StudioLayer> get layers {
  if (_layers is EqualUnmodifiableListView) return _layers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_layers);
}

 final  List<MediaSource> _sources;
@override@JsonKey() List<MediaSource> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override final  Microseconds? duration;
@override@JsonKey() final  ProjectStage stage;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? coverPath;
 final  Map<String, dynamic> _metadata;
@override@JsonKey() Map<String, dynamic> get metadata {
  if (_metadata is EqualUnmodifiableMapView) return _metadata;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_metadata);
}


/// Create a copy of StudioProject
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudioProjectCopyWith<_StudioProject> get copyWith => __$StudioProjectCopyWithImpl<_StudioProject>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudioProjectToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudioProject&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.aspectRatio, aspectRatio) || other.aspectRatio == aspectRatio)&&(identical(other.targetHeight, targetHeight) || other.targetHeight == targetHeight)&&(identical(other.fps, fps) || other.fps == fps)&&(identical(other.masterAudioTrackId, masterAudioTrackId) || other.masterAudioTrackId == masterAudioTrackId)&&const DeepCollectionEquality().equals(other._tracks, _tracks)&&const DeepCollectionEquality().equals(other._layers, _layers)&&const DeepCollectionEquality().equals(other._sources, _sources)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.coverPath, coverPath) || other.coverPath == coverPath)&&const DeepCollectionEquality().equals(other._metadata, _metadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,aspectRatio,targetHeight,fps,masterAudioTrackId,const DeepCollectionEquality().hash(_tracks),const DeepCollectionEquality().hash(_layers),const DeepCollectionEquality().hash(_sources),duration,stage,createdAt,updatedAt,coverPath,const DeepCollectionEquality().hash(_metadata));

@override
String toString() {
  return 'StudioProject(id: $id, name: $name, aspectRatio: $aspectRatio, targetHeight: $targetHeight, fps: $fps, masterAudioTrackId: $masterAudioTrackId, tracks: $tracks, layers: $layers, sources: $sources, duration: $duration, stage: $stage, createdAt: $createdAt, updatedAt: $updatedAt, coverPath: $coverPath, metadata: $metadata)';
}


}

/// @nodoc
abstract mixin class _$StudioProjectCopyWith<$Res> implements $StudioProjectCopyWith<$Res> {
  factory _$StudioProjectCopyWith(_StudioProject value, $Res Function(_StudioProject) _then) = __$StudioProjectCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, String name, AspectRatioPreset aspectRatio, int targetHeight, int fps, StudioId? masterAudioTrackId, List<StudioTrack> tracks, List<StudioLayer> layers, List<MediaSource> sources, Microseconds? duration, ProjectStage stage, DateTime createdAt, DateTime updatedAt, String? coverPath, Map<String, dynamic> metadata
});




}
/// @nodoc
class __$StudioProjectCopyWithImpl<$Res>
    implements _$StudioProjectCopyWith<$Res> {
  __$StudioProjectCopyWithImpl(this._self, this._then);

  final _StudioProject _self;
  final $Res Function(_StudioProject) _then;

/// Create a copy of StudioProject
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? aspectRatio = null,Object? targetHeight = null,Object? fps = null,Object? masterAudioTrackId = freezed,Object? tracks = null,Object? layers = null,Object? sources = null,Object? duration = freezed,Object? stage = null,Object? createdAt = null,Object? updatedAt = null,Object? coverPath = freezed,Object? metadata = null,}) {
  return _then(_StudioProject(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,aspectRatio: null == aspectRatio ? _self.aspectRatio : aspectRatio // ignore: cast_nullable_to_non_nullable
as AspectRatioPreset,targetHeight: null == targetHeight ? _self.targetHeight : targetHeight // ignore: cast_nullable_to_non_nullable
as int,fps: null == fps ? _self.fps : fps // ignore: cast_nullable_to_non_nullable
as int,masterAudioTrackId: freezed == masterAudioTrackId ? _self.masterAudioTrackId : masterAudioTrackId // ignore: cast_nullable_to_non_nullable
as StudioId?,tracks: null == tracks ? _self._tracks : tracks // ignore: cast_nullable_to_non_nullable
as List<StudioTrack>,layers: null == layers ? _self._layers : layers // ignore: cast_nullable_to_non_nullable
as List<StudioLayer>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<MediaSource>,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds?,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as ProjectStage,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,coverPath: freezed == coverPath ? _self.coverPath : coverPath // ignore: cast_nullable_to_non_nullable
as String?,metadata: null == metadata ? _self._metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
