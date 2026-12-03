library;

import 'dart:ui' show BlendMode, Offset;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'transform.freezed.dart';
part 'transform.g.dart';

/// محوّل Offset إلى/من قائمة JSON [dx, dy].
class OffsetConverter implements JsonConverter<Offset, List<double>> {
  const OffsetConverter();

  @override
  Offset fromJson(List<double> json) => Offset(json[0], json[1]);

  @override
  List<double> toJson(Offset offset) => [offset.dx, offset.dy];
}

@freezed
abstract class StudioTransform with _$StudioTransform {
  const factory StudioTransform({
    @OffsetConverter() @Default(Offset(0.5, 0.5)) Offset position,
    @Default(1.0) double scale,
    @Default(0.0) double rotationDegrees,
    @OffsetConverter() @Default(Offset(0.5, 0.5)) Offset anchor,
    @Default(1.0) double opacity,
    @Default(false) bool flipX,
    @Default(false) bool flipY,
    @Default(null) BlendMode? blendMode,
  }) = _StudioTransform;

  factory StudioTransform.fromJson(Map<String, dynamic> json) =>
      _$StudioTransformFromJson(json);

  const StudioTransform._();

  static const StudioTransform identity = StudioTransform();
}
