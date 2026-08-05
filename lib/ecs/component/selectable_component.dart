import '../component.dart';

/// Selection component for interactive entities.
class SelectableComponent implements Component {
  const SelectableComponent({
    this.selectable = true,
    this.selected = false,
    this.hoverable = true,
    this.hovered = false,
  });

  final bool selectable;
  final bool selected;
  final bool hoverable;
  final bool hovered;

  SelectableComponent copyWith({
    bool? selectable,
    bool? selected,
    bool? hoverable,
    bool? hovered,
  }) {
    return SelectableComponent(
      selectable: selectable ?? this.selectable,
      selected: selected ?? this.selected,
      hoverable: hoverable ?? this.hoverable,
      hovered: hovered ?? this.hovered,
    );
  }
}
