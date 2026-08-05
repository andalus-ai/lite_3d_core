import 'dart:typed_data';

import 'sampler.dart';

/// Texture representation for PBR materials
class Texture3D {
  const Texture3D({
    required this.id,
    this.imageData,
    this.uri,
    this.sampler = const Sampler(),
    this.mimeType = 'image/png',
  });

  final String id;
  final Uint8List? imageData;
  final String? uri;
  final Sampler sampler;
  final String mimeType;

  bool get isEmbedded => imageData != null;
  bool get isExternal => uri != null;
}
