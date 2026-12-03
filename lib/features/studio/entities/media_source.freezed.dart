// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
MediaSource _$MediaSourceFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'file':
          return MediaSourceFile.fromJson(
            json
          );
                case 'asset':
          return MediaSourceAsset.fromJson(
            json
          );
                case 'remote':
          return MediaSourceRemote.fromJson(
            json
          );
                case 'generated':
          return MediaSourceGenerated.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'MediaSource',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$MediaSource {

 StudioId get id; Microseconds get duration; int? get width; int? get height;
/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSourceCopyWith<MediaSource> get copyWith => _$MediaSourceCopyWithImpl<MediaSource>(this as MediaSource, _$identity);

  /// Serializes this MediaSource to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSource&&(identical(other.id, id) || other.id == id)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,duration,width,height);

@override
String toString() {
  return 'MediaSource(id: $id, duration: $duration, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $MediaSourceCopyWith<$Res>  {
  factory $MediaSourceCopyWith(MediaSource value, $Res Function(MediaSource) _then) = _$MediaSourceCopyWithImpl;
@useResult
$Res call({
 String id, int duration, int width, int height
});




}
/// @nodoc
class _$MediaSourceCopyWithImpl<$Res>
    implements $MediaSourceCopyWith<$Res> {
  _$MediaSourceCopyWithImpl(this._self, this._then);

  final MediaSource _self;
  final $Res Function(MediaSource) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? duration = null,Object? width = null,Object? height = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width! : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height! : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MediaSource].
extension MediaSourcePatterns on MediaSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MediaSourceFile value)?  file,TResult Function( MediaSourceAsset value)?  asset,TResult Function( MediaSourceRemote value)?  remote,TResult Function( MediaSourceGenerated value)?  generated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MediaSourceFile() when file != null:
return file(_that);case MediaSourceAsset() when asset != null:
return asset(_that);case MediaSourceRemote() when remote != null:
return remote(_that);case MediaSourceGenerated() when generated != null:
return generated(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MediaSourceFile value)  file,required TResult Function( MediaSourceAsset value)  asset,required TResult Function( MediaSourceRemote value)  remote,required TResult Function( MediaSourceGenerated value)  generated,}){
final _that = this;
switch (_that) {
case MediaSourceFile():
return file(_that);case MediaSourceAsset():
return asset(_that);case MediaSourceRemote():
return remote(_that);case MediaSourceGenerated():
return generated(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MediaSourceFile value)?  file,TResult? Function( MediaSourceAsset value)?  asset,TResult? Function( MediaSourceRemote value)?  remote,TResult? Function( MediaSourceGenerated value)?  generated,}){
final _that = this;
switch (_that) {
case MediaSourceFile() when file != null:
return file(_that);case MediaSourceAsset() when asset != null:
return asset(_that);case MediaSourceRemote() when remote != null:
return remote(_that);case MediaSourceGenerated() when generated != null:
return generated(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( StudioId id,  String path,  String mimeType,  Microseconds duration,  int width,  int height,  int rotationDegrees,  int sizeBytes,  String? thumbnailPath,  DateTime? createdAt)?  file,TResult Function( StudioId id,  String assetKey,  String mimeType,  Microseconds duration,  int width,  int height)?  asset,TResult Function( StudioId id,  String url,  String mimeType,  Microseconds duration,  int? width,  int? height,  String? thumbnailUrl)?  remote,TResult Function( StudioId id,  GeneratedKind kind,  Microseconds duration,  int width,  int height,  Map<String, dynamic>? params)?  generated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MediaSourceFile() when file != null:
return file(_that.id,_that.path,_that.mimeType,_that.duration,_that.width,_that.height,_that.rotationDegrees,_that.sizeBytes,_that.thumbnailPath,_that.createdAt);case MediaSourceAsset() when asset != null:
return asset(_that.id,_that.assetKey,_that.mimeType,_that.duration,_that.width,_that.height);case MediaSourceRemote() when remote != null:
return remote(_that.id,_that.url,_that.mimeType,_that.duration,_that.width,_that.height,_that.thumbnailUrl);case MediaSourceGenerated() when generated != null:
return generated(_that.id,_that.kind,_that.duration,_that.width,_that.height,_that.params);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( StudioId id,  String path,  String mimeType,  Microseconds duration,  int width,  int height,  int rotationDegrees,  int sizeBytes,  String? thumbnailPath,  DateTime? createdAt)  file,required TResult Function( StudioId id,  String assetKey,  String mimeType,  Microseconds duration,  int width,  int height)  asset,required TResult Function( StudioId id,  String url,  String mimeType,  Microseconds duration,  int? width,  int? height,  String? thumbnailUrl)  remote,required TResult Function( StudioId id,  GeneratedKind kind,  Microseconds duration,  int width,  int height,  Map<String, dynamic>? params)  generated,}) {final _that = this;
switch (_that) {
case MediaSourceFile():
return file(_that.id,_that.path,_that.mimeType,_that.duration,_that.width,_that.height,_that.rotationDegrees,_that.sizeBytes,_that.thumbnailPath,_that.createdAt);case MediaSourceAsset():
return asset(_that.id,_that.assetKey,_that.mimeType,_that.duration,_that.width,_that.height);case MediaSourceRemote():
return remote(_that.id,_that.url,_that.mimeType,_that.duration,_that.width,_that.height,_that.thumbnailUrl);case MediaSourceGenerated():
return generated(_that.id,_that.kind,_that.duration,_that.width,_that.height,_that.params);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( StudioId id,  String path,  String mimeType,  Microseconds duration,  int width,  int height,  int rotationDegrees,  int sizeBytes,  String? thumbnailPath,  DateTime? createdAt)?  file,TResult? Function( StudioId id,  String assetKey,  String mimeType,  Microseconds duration,  int width,  int height)?  asset,TResult? Function( StudioId id,  String url,  String mimeType,  Microseconds duration,  int? width,  int? height,  String? thumbnailUrl)?  remote,TResult? Function( StudioId id,  GeneratedKind kind,  Microseconds duration,  int width,  int height,  Map<String, dynamic>? params)?  generated,}) {final _that = this;
switch (_that) {
case MediaSourceFile() when file != null:
return file(_that.id,_that.path,_that.mimeType,_that.duration,_that.width,_that.height,_that.rotationDegrees,_that.sizeBytes,_that.thumbnailPath,_that.createdAt);case MediaSourceAsset() when asset != null:
return asset(_that.id,_that.assetKey,_that.mimeType,_that.duration,_that.width,_that.height);case MediaSourceRemote() when remote != null:
return remote(_that.id,_that.url,_that.mimeType,_that.duration,_that.width,_that.height,_that.thumbnailUrl);case MediaSourceGenerated() when generated != null:
return generated(_that.id,_that.kind,_that.duration,_that.width,_that.height,_that.params);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class MediaSourceFile extends MediaSource {
  const MediaSourceFile({required this.id, required this.path, required this.mimeType, required this.duration, required this.width, required this.height, this.rotationDegrees = 0, this.sizeBytes = 0, this.thumbnailPath, this.createdAt, final  String? $type}): $type = $type ?? 'file',super._();
  factory MediaSourceFile.fromJson(Map<String, dynamic> json) => _$MediaSourceFileFromJson(json);

@override final  StudioId id;
 final  String path;
 final  String mimeType;
@override final  Microseconds duration;
@override final  int width;
@override final  int height;
@JsonKey() final  int rotationDegrees;
@JsonKey() final  int sizeBytes;
 final  String? thumbnailPath;
 final  DateTime? createdAt;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSourceFileCopyWith<MediaSourceFile> get copyWith => _$MediaSourceFileCopyWithImpl<MediaSourceFile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaSourceFileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSourceFile&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.rotationDegrees, rotationDegrees) || other.rotationDegrees == rotationDegrees)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.thumbnailPath, thumbnailPath) || other.thumbnailPath == thumbnailPath)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,path,mimeType,duration,width,height,rotationDegrees,sizeBytes,thumbnailPath,createdAt);

@override
String toString() {
  return 'MediaSource.file(id: $id, path: $path, mimeType: $mimeType, duration: $duration, width: $width, height: $height, rotationDegrees: $rotationDegrees, sizeBytes: $sizeBytes, thumbnailPath: $thumbnailPath, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $MediaSourceFileCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaSourceFileCopyWith(MediaSourceFile value, $Res Function(MediaSourceFile) _then) = _$MediaSourceFileCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, String path, String mimeType, Microseconds duration, int width, int height, int rotationDegrees, int sizeBytes, String? thumbnailPath, DateTime? createdAt
});




}
/// @nodoc
class _$MediaSourceFileCopyWithImpl<$Res>
    implements $MediaSourceFileCopyWith<$Res> {
  _$MediaSourceFileCopyWithImpl(this._self, this._then);

  final MediaSourceFile _self;
  final $Res Function(MediaSourceFile) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? mimeType = null,Object? duration = null,Object? width = null,Object? height = null,Object? rotationDegrees = null,Object? sizeBytes = null,Object? thumbnailPath = freezed,Object? createdAt = freezed,}) {
  return _then(MediaSourceFile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,rotationDegrees: null == rotationDegrees ? _self.rotationDegrees : rotationDegrees // ignore: cast_nullable_to_non_nullable
as int,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,thumbnailPath: freezed == thumbnailPath ? _self.thumbnailPath : thumbnailPath // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MediaSourceAsset extends MediaSource {
  const MediaSourceAsset({required this.id, required this.assetKey, required this.mimeType, required this.duration, required this.width, required this.height, final  String? $type}): $type = $type ?? 'asset',super._();
  factory MediaSourceAsset.fromJson(Map<String, dynamic> json) => _$MediaSourceAssetFromJson(json);

@override final  StudioId id;
 final  String assetKey;
 final  String mimeType;
@override final  Microseconds duration;
@override final  int width;
@override final  int height;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSourceAssetCopyWith<MediaSourceAsset> get copyWith => _$MediaSourceAssetCopyWithImpl<MediaSourceAsset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaSourceAssetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSourceAsset&&(identical(other.id, id) || other.id == id)&&(identical(other.assetKey, assetKey) || other.assetKey == assetKey)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,assetKey,mimeType,duration,width,height);

@override
String toString() {
  return 'MediaSource.asset(id: $id, assetKey: $assetKey, mimeType: $mimeType, duration: $duration, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $MediaSourceAssetCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaSourceAssetCopyWith(MediaSourceAsset value, $Res Function(MediaSourceAsset) _then) = _$MediaSourceAssetCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, String assetKey, String mimeType, Microseconds duration, int width, int height
});




}
/// @nodoc
class _$MediaSourceAssetCopyWithImpl<$Res>
    implements $MediaSourceAssetCopyWith<$Res> {
  _$MediaSourceAssetCopyWithImpl(this._self, this._then);

  final MediaSourceAsset _self;
  final $Res Function(MediaSourceAsset) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? assetKey = null,Object? mimeType = null,Object? duration = null,Object? width = null,Object? height = null,}) {
  return _then(MediaSourceAsset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,assetKey: null == assetKey ? _self.assetKey : assetKey // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MediaSourceRemote extends MediaSource {
  const MediaSourceRemote({required this.id, required this.url, required this.mimeType, required this.duration, this.width, this.height, this.thumbnailUrl, final  String? $type}): $type = $type ?? 'remote',super._();
  factory MediaSourceRemote.fromJson(Map<String, dynamic> json) => _$MediaSourceRemoteFromJson(json);

@override final  StudioId id;
 final  String url;
 final  String mimeType;
@override final  Microseconds duration;
@override final  int? width;
@override final  int? height;
 final  String? thumbnailUrl;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSourceRemoteCopyWith<MediaSourceRemote> get copyWith => _$MediaSourceRemoteCopyWithImpl<MediaSourceRemote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaSourceRemoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSourceRemote&&(identical(other.id, id) || other.id == id)&&(identical(other.url, url) || other.url == url)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,url,mimeType,duration,width,height,thumbnailUrl);

@override
String toString() {
  return 'MediaSource.remote(id: $id, url: $url, mimeType: $mimeType, duration: $duration, width: $width, height: $height, thumbnailUrl: $thumbnailUrl)';
}


}

/// @nodoc
abstract mixin class $MediaSourceRemoteCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaSourceRemoteCopyWith(MediaSourceRemote value, $Res Function(MediaSourceRemote) _then) = _$MediaSourceRemoteCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, String url, String mimeType, Microseconds duration, int? width, int? height, String? thumbnailUrl
});




}
/// @nodoc
class _$MediaSourceRemoteCopyWithImpl<$Res>
    implements $MediaSourceRemoteCopyWith<$Res> {
  _$MediaSourceRemoteCopyWithImpl(this._self, this._then);

  final MediaSourceRemote _self;
  final $Res Function(MediaSourceRemote) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? url = null,Object? mimeType = null,Object? duration = null,Object? width = freezed,Object? height = freezed,Object? thumbnailUrl = freezed,}) {
  return _then(MediaSourceRemote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MediaSourceGenerated extends MediaSource {
  const MediaSourceGenerated({required this.id, required this.kind, required this.duration, required this.width, required this.height, final  Map<String, dynamic>? params, final  String? $type}): _params = params,$type = $type ?? 'generated',super._();
  factory MediaSourceGenerated.fromJson(Map<String, dynamic> json) => _$MediaSourceGeneratedFromJson(json);

@override final  StudioId id;
 final  GeneratedKind kind;
@override final  Microseconds duration;
@override final  int width;
@override final  int height;
 final  Map<String, dynamic>? _params;
 Map<String, dynamic>? get params {
  final value = _params;
  if (value == null) return null;
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaSourceGeneratedCopyWith<MediaSourceGenerated> get copyWith => _$MediaSourceGeneratedCopyWithImpl<MediaSourceGenerated>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MediaSourceGeneratedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaSourceGenerated&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&const DeepCollectionEquality().equals(other._params, _params));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,duration,width,height,const DeepCollectionEquality().hash(_params));

@override
String toString() {
  return 'MediaSource.generated(id: $id, kind: $kind, duration: $duration, width: $width, height: $height, params: $params)';
}


}

/// @nodoc
abstract mixin class $MediaSourceGeneratedCopyWith<$Res> implements $MediaSourceCopyWith<$Res> {
  factory $MediaSourceGeneratedCopyWith(MediaSourceGenerated value, $Res Function(MediaSourceGenerated) _then) = _$MediaSourceGeneratedCopyWithImpl;
@override @useResult
$Res call({
 StudioId id, GeneratedKind kind, Microseconds duration, int width, int height, Map<String, dynamic>? params
});




}
/// @nodoc
class _$MediaSourceGeneratedCopyWithImpl<$Res>
    implements $MediaSourceGeneratedCopyWith<$Res> {
  _$MediaSourceGeneratedCopyWithImpl(this._self, this._then);

  final MediaSourceGenerated _self;
  final $Res Function(MediaSourceGenerated) _then;

/// Create a copy of MediaSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? duration = null,Object? width = null,Object? height = null,Object? params = freezed,}) {
  return _then(MediaSourceGenerated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as StudioId,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as GeneratedKind,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Microseconds,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,params: freezed == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
