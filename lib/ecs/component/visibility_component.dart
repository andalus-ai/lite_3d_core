import '../component.dart';

/// Visibility component for controlling entity visibility.
class VisibilityComponent implements Component {
  const VisibilityComponent({
    this.visible = true,
    this.castShadow = true,
    this.receiveShadow = true,
  });

  final bool visible;
  final bool castShadow;
  final bool receiveShadow;

  VisibilityComponent copyWith({
    bool? visible,
    bool? castShadow,
    bool? receiveShadow,
  }) {
    return VisibilityComponent(
      visible: visible ?? this.visible,
      castShadow: castShadow ?? this.castShadow,
      receiveShadow: receiveShadow ?? this.receiveShadow,
    );
  }
}
