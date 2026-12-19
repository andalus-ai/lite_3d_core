import '../component.dart';

/// Simple tag component for entity categorization
class TagComponent implements Component {
  const TagComponent(this.tag);

  final String tag;

  TagComponent copyWith({String? tag}) {
    return TagComponent(tag ?? this.tag);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TagComponent &&
          runtimeType == other.runtimeType &&
          tag == other.tag;

  @override
  int get hashCode => tag.hashCode;
}
