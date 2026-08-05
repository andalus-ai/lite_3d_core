/// Texture sampler configuration
class Sampler {
  const Sampler({
    this.wrapS = WrapMode.repeat,
    this.wrapT = WrapMode.repeat,
    this.minFilter = FilterMode.linearMipmapLinear,
    this.magFilter = FilterMode.linear,
  });

  final WrapMode wrapS;
  final WrapMode wrapT;
  final FilterMode minFilter;
  final FilterMode magFilter;
}

enum WrapMode { clamp, repeat, mirroredRepeat }

enum FilterMode {
  nearest,
  linear,
  nearestMipmapNearest,
  linearMipmapNearest,
  nearestMipmapLinear,
  linearMipmapLinear,
}
