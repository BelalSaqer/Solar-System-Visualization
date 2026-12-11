import 'dart:math' as math;

/// A direction or position in three dimensions.
class Vec3 {
  final double x;
  final double y;
  final double z;

  const Vec3(this.x, this.y, this.z);

  double get length => math.sqrt(dot(this));

  Vec3 get normalized => this * (1 / length);

  Vec3 operator +(Vec3 other) => Vec3(x + other.x, y + other.y, z + other.z);

  Vec3 operator *(double factor) => Vec3(x * factor, y * factor, z * factor);

  double dot(Vec3 other) => x * other.x + y * other.y + z * other.z;

  Vec3 cross(Vec3 other) => Vec3(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x);
}
