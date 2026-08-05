import '../../scene/material_3d.dart';
import '../component.dart';

/// Material reference component.
class MaterialComponent implements Component {
  const MaterialComponent({required this.material});

  final Material3D material;

  MaterialComponent copyWith({Material3D? material}) {
    return MaterialComponent(material: material ?? this.material);
  }
}
