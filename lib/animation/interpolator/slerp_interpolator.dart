import 'dart:math' as math;

import '../interpolator.dart';

/// Spherical linear interpolation for quaternions.
class SlerpInterpolator extends Interpolator<List<double>> {
  const SlerpInterpolator();

  @override
  List<double> interpolate(List<double> from, List<double> to, double t) {
    if (from.length != 4 || to.length != 4) {
      return from;
    }

    final dot =
        from[0] * to[0] + from[1] * to[1] + from[2] * to[2] + from[3] * to[3];
    final absDot = dot.abs();

    // If quaternions are nearly identical, use linear interpolation
    if (absDot > 0.9995) {
      return [
            from[0] + (to[0] - from[0]) * t,
            from[1] + (to[1] - from[1]) * t,
            from[2] + (to[2] - from[2]) * t,
            from[3] + (to[3] - from[3]) * t,
          ]
          .map(
            (v) =>
                v /
                math.sqrt(
                  from[0] * from[0] +
                      from[1] * from[1] +
                      from[2] * from[2] +
                      from[3] * from[3],
                ),
          )
          .toList();
    }

    final theta = math.acos(absDot);
    final sinTheta = math.sin(theta);

    final a = math.sin((1.0 - t) * theta) / sinTheta;
    final b = math.sin(t * theta) / sinTheta;

    if (dot < 0) {
      return [
        from[0] * a - to[0] * b,
        from[1] * a - to[1] * b,
        from[2] * a - to[2] * b,
        from[3] * a - to[3] * b,
      ];
    }

    return [
      from[0] * a + to[0] * b,
      from[1] * a + to[1] * b,
      from[2] * a + to[2] * b,
      from[3] * a + to[3] * b,
    ];
  }
}
