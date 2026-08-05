/// Fog configuration
class Fog {
  const Fog({
    this.color = const [0.5, 0.6, 0.7],
    this.density = 0.01,
    this.start = 0,
    this.end = 100,
    this.type = FogType.linear,
  });

  final List<double> color;
  final double density;
  final double start;
  final double end;
  final FogType type;
}

enum FogType { linear, exponential, exponentialSquared }
