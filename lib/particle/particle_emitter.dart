import '../scene/vec_3d.dart';
import 'particle_system.dart';

/// Particle emitter
class ParticleEmitter {
  final ParticleSystem system;
  final List<_Particle> _particles = [];
  double _time = 0;

  ParticleEmitter(this.system);

  /// Updates the emitter
  void update(double deltaTime) {
    _time += deltaTime;

    // Emit new particles
    if (system.burst) {
      _emitBurst();
    } else {
      _emitContinuous(deltaTime);
    }

    // Update existing particles
    for (final particle in _particles) {
      particle.update(deltaTime);
    }

    // Remove dead particles
    _particles.removeWhere((p) => !p.isAlive);
  }

  void _emitContinuous(double deltaTime) {
    final count = (system.emissionRate * deltaTime).round();
    for (var i = 0; i < count; i++) {
      _emitParticle();
    }
  }

  void _emitBurst() {
    for (var i = 0; i < system.maxParticles; i++) {
      _emitParticle();
    }
  }

  void _emitParticle() {
    if (_particles.length >= system.maxParticles) return;

    final position = _randomPosition();
    final velocity = _randomVelocity();

    _particles.add(
      _Particle(
        position: position,
        velocity: velocity,
        lifetime: system.lifetime,
        size: system.startSize,
        color: system.startColor,
      ),
    );
  }

  Vec3 _randomPosition() {
    // Implementation depends on shape
    return Vec3.zero;
  }

  Vec3 _randomVelocity() {
    final random = Vec3(
      (DateTime.now().microsecondsSinceEpoch % 1000) / 1000.0,
      (DateTime.now().microsecondsSinceEpoch % 1000) / 1000.0,
      (DateTime.now().microsecondsSinceEpoch % 1000) / 1000.0,
    );
    return random.normalized() * system.startSpeed;
  }
}

class _Particle {
  Vec3 position;
  Vec3 velocity;
  double remainingLifetime;
  double size;
  List<double> color;

  _Particle({
    required this.position,
    required this.velocity,
    required double lifetime,
    required this.size,
    required this.color,
  }) : remainingLifetime = lifetime;

  bool get isAlive => remainingLifetime > 0;

  void update(double deltaTime) {
    remainingLifetime -= deltaTime;
    position += velocity * deltaTime;
    // Apply gravity, etc.
  }
}
