import 'dart:math';

import '../scene/vec_3d.dart';
import 'camera_3d.dart';

class OrbitCamera implements Camera3D {
  const OrbitCamera({
    required this.theta,
    required this.phi,
    required this.radius,
    this.target = Vec3.zero,
    this.up = const Vec3(0, 1, 0),
    this.fov = 45.0,
    this.near = 0.1,
    this.far = 1000.0,
  });

  final double theta; // Horizontal angle (degrees)
  final double phi; // Vertical angle (degrees)
  final double radius; // Distance from target
  final Vec3 target;
  final Vec3 up;
  final double fov;
  final double near;
  final double far;

  @override
  Vec3 get position {
    final thetaRad = theta * 3.14159 / 180;
    final phiRad = phi * 3.14159 / 180;
    return Vec3(
      target.x + radius * cos(thetaRad) * cos(phiRad),
      target.y + radius * sin(phiRad),
      target.z + radius * sin(thetaRad) * cos(phiRad),
    );
  }

  @override
  List<List<double>> get viewMatrix {
    // Implementation would compute view matrix from position, target, up
    return [
      [1, 0, 0, 0],
      [0, 1, 0, 0],
      [0, 0, 1, 0],
      [0, 0, 0, 1],
    ];
  }

  @override
  List<List<double>> get projectionMatrix {
    // Implementation would compute projection matrix
    return [
      [1, 0, 0, 0],
      [0, 1, 0, 0],
      [0, 0, 1, 0],
      [0, 0, 0, 1],
    ];
  }

  /// Creates a default perspective camera
  factory OrbitCamera.defaultPosition() {
    return const OrbitCamera(theta: 45, phi: 30, radius: 5);
  }
}
