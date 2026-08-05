import '../scene/vec_3d.dart';
import '../scene/material_3d.dart';

/// Particle system for effects
class ParticleSystem {
  const ParticleSystem({
    required this.maxParticles,
    this.material,
    this.texture,
    this.emissionRate = 10,
    this.lifetime = 1.0,
    this.startSpeed = 1.0,
    this.endSpeed = 0.0,
    this.startSize = 0.1,
    this.endSize = 0.0,
    this.startColor = const [1, 1, 1, 1],
    this.endColor = const [1, 1, 1, 0],
    this.gravity = Vec3.zero,
    this.spread = 1.0,
    this.shape = ParticleShape.sphere,
    this.burst = false,
    this.loop = true,
  });

  final int maxParticles;
  final Material3D? material;
  final String? texture;
  final double emissionRate;
  final double lifetime;
  final double startSpeed;
  final double endSpeed;
  final double startSize;
  final double endSize;
  final List<double> startColor;
  final List<double> endColor;
  final Vec3 gravity;
  final double spread;
  final ParticleShape shape;
  final bool burst;
  final bool loop;

  /// Creates a copy with modified parameters
  ParticleSystem copyWith({
    int? maxParticles,
    Material3D? material,
    String? texture,
    double? emissionRate,
    double? lifetime,
    double? startSpeed,
    double? endSpeed,
    double? startSize,
    double? endSize,
    List<double>? startColor,
    List<double>? endColor,
    Vec3? gravity,
    double? spread,
    ParticleShape? shape,
    bool? burst,
    bool? loop,
  }) {
    return ParticleSystem(
      maxParticles: maxParticles ?? this.maxParticles,
      material: material ?? this.material,
      texture: texture ?? this.texture,
      emissionRate: emissionRate ?? this.emissionRate,
      lifetime: lifetime ?? this.lifetime,
      startSpeed: startSpeed ?? this.startSpeed,
      endSpeed: endSpeed ?? this.endSpeed,
      startSize: startSize ?? this.startSize,
      endSize: endSize ?? this.endSize,
      startColor: startColor ?? this.startColor,
      endColor: endColor ?? this.endColor,
      gravity: gravity ?? this.gravity,
      spread: spread ?? this.spread,
      shape: shape ?? this.shape,
      burst: burst ?? this.burst,
      loop: loop ?? this.loop,
    );
  }
}

enum ParticleShape { sphere, hemisphere, cone, box, ring }
