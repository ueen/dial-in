import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'style_settings.g.dart';

/// The amount of skeuomorphic depth, switchable in the style lab so the owner
/// can compare looks across the whole app. Not persisted yet.
@riverpod
class SurfaceDepthSetting extends _$SurfaceDepthSetting {
  @override
  SurfaceDepth build() => SurfaceDepth.glossy;

  // A setter-style method reads better at the call site than `state =`.
  // ignore: use_setters_to_change_properties
  void select(SurfaceDepth depth) => state = depth;
}
