import '../component.dart';

/// Metadata component for linking entities to chart data.
class MetadataComponent implements Component {
  const MetadataComponent({
    this.datumId,
    this.seriesId,
    this.category,
    this.value,
    this.customData,
  });

  final String? datumId;
  final String? seriesId;
  final String? category;
  final double? value;
  final Map<String, dynamic>? customData;

  MetadataComponent copyWith({
    String? datumId,
    String? seriesId,
    String? category,
    double? value,
    Map<String, dynamic>? customData,
  }) {
    return MetadataComponent(
      datumId: datumId ?? this.datumId,
      seriesId: seriesId ?? this.seriesId,
      category: category ?? this.category,
      value: value ?? this.value,
      customData: customData ?? this.customData,
    );
  }
}
