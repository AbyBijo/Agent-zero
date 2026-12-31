// GENERATED from avatars/make_avatars.py (polygon source of truth).
// Do not hand-edit; regenerate if the avatar artwork changes.
// Origami animals, 100x100 design space, cream facets on black.

import 'dart:ui';

enum AvatarShapeKind { poly, circle, line }

class AvatarShape {
  final AvatarShapeKind kind;
  final Color fill;
  final List<double> points; // flat x,y pairs (poly/line)
  final double radius; // circle only
  final double strokeWidth; // line only, design units
  const AvatarShape.poly(this.fill, this.points)
      : kind = AvatarShapeKind.poly,
        radius = 0,
        strokeWidth = 0;
  const AvatarShape.circle(this.fill, this.points, this.radius)
      : kind = AvatarShapeKind.circle,
        strokeWidth = 0;
  const AvatarShape.line(this.fill, this.strokeWidth, this.points)
      : kind = AvatarShapeKind.line,
        radius = 0;
}

class AvatarDef {
  final String id;
  final String name;
  final List<AvatarShape> shapes;
  const AvatarDef(this.id, this.name, this.shapes);
}

const List<AvatarDef> kAvatars = [
  AvatarDef('penguin', 'Penguin', [
    AvatarShape.poly(Color(0xFF2B2B2B), [24, 50, 13, 69, 27, 71]),
    AvatarShape.poly(Color(0xFF2B2B2B), [76, 50, 87, 69, 73, 71]),
    AvatarShape.poly(Color(0xFF3D3D3D), [50, 13, 71, 28, 76, 60, 64, 86, 36, 86, 24, 60, 29, 28]),
    AvatarShape.poly(Color(0xFF2B2B2B), [50, 13, 71, 28, 76, 60, 64, 86, 50, 86]),
    AvatarShape.poly(Color(0xFFF4EFE6), [50, 36, 63, 47, 61, 71, 50, 83, 39, 71, 37, 47]),
    AvatarShape.poly(Color(0xFFD8D2C4), [37, 47, 50, 36, 50, 83, 39, 71]),
    AvatarShape.circle(Color(0xFFF4EFE6), [41, 31], 2.5),
    AvatarShape.circle(Color(0xFFF4EFE6), [59, 31], 2.5),
    AvatarShape.poly(Color(0xFFB0A894), [45, 37, 55, 37, 50, 45]),
    AvatarShape.poly(Color(0xFF7E7768), [37, 86, 46, 86, 41, 92]),
    AvatarShape.poly(Color(0xFF7E7768), [54, 86, 63, 86, 59, 92]),
  ]),
  AvatarDef('fox', 'Fox', [
    AvatarShape.poly(Color(0xFFB0A894), [20, 40, 28, 10, 45, 30]),
    AvatarShape.poly(Color(0xFF7E7768), [80, 40, 72, 10, 55, 30]),
    AvatarShape.poly(Color(0xFF7E7768), [27, 33, 31, 18, 40, 29]),
    AvatarShape.poly(Color(0xFF0A0A0A), [73, 33, 69, 18, 60, 29]),
    AvatarShape.poly(Color(0xFFF4EFE6), [20, 40, 80, 40, 66, 68, 50, 86, 34, 68]),
    AvatarShape.poly(Color(0xFFD8D2C4), [20, 40, 80, 40, 50, 54]),
    AvatarShape.poly(Color(0xFFF4EFE6), [20, 40, 50, 54, 34, 68]),
    AvatarShape.poly(Color(0xFFB0A894), [80, 40, 50, 54, 66, 68]),
    AvatarShape.poly(Color(0xFFF4EFE6), [39, 67, 61, 67, 50, 86]),
    AvatarShape.poly(Color(0xFF0A0A0A), [45, 77, 55, 77, 50, 83]),
    AvatarShape.poly(Color(0xFF0A0A0A), [32, 53, 41, 51, 36, 57]),
    AvatarShape.poly(Color(0xFF0A0A0A), [68, 53, 59, 51, 64, 57]),
  ]),
  AvatarDef('crane', 'Crane', [
    AvatarShape.poly(Color(0xFFB0A894), [30, 60, 12, 32, 36, 52]),
    AvatarShape.poly(Color(0xFFF4EFE6), [34, 58, 50, 16, 50, 58]),
    AvatarShape.poly(Color(0xFFD8D2C4), [50, 16, 66, 58, 50, 58]),
    AvatarShape.poly(Color(0xFFD8D2C4), [28, 60, 50, 50, 72, 60, 50, 74]),
    AvatarShape.poly(Color(0xFFB0A894), [50, 50, 72, 60, 50, 74]),
    AvatarShape.poly(Color(0xFFF4EFE6), [64, 56, 79, 27, 86, 31, 71, 59]),
    AvatarShape.poly(Color(0xFFB0A894), [79, 27, 94, 33, 81, 36]),
    AvatarShape.circle(Color(0xFF0A0A0A), [80.5, 30.5], 1.7),
    AvatarShape.poly(Color(0xFF7E7768), [42, 74, 46, 74, 44, 82]),
    AvatarShape.poly(Color(0xFF7E7768), [54, 74, 58, 74, 56, 82]),
  ]),
  AvatarDef('owl', 'Owl', [
    AvatarShape.poly(Color(0xFF7E7768), [26, 32, 23, 13, 41, 22]),
    AvatarShape.poly(Color(0xFF7E7768), [74, 32, 77, 13, 59, 22]),
    AvatarShape.poly(Color(0xFFD8D2C4), [24, 30, 76, 30, 78, 58, 64, 81, 36, 81, 22, 58]),
    AvatarShape.poly(Color(0xFFB0A894), [24, 30, 50, 42, 36, 81, 22, 58]),
    AvatarShape.poly(Color(0xFFF4EFE6), [32, 34, 50, 45, 68, 34, 66, 62, 50, 75, 34, 62]),
    AvatarShape.circle(Color(0xFFF4EFE6), [40, 48], 8.5),
    AvatarShape.circle(Color(0xFFF4EFE6), [60, 48], 8.5),
    AvatarShape.circle(Color(0xFF0A0A0A), [40, 48], 3.6),
    AvatarShape.circle(Color(0xFF0A0A0A), [60, 48], 3.6),
    AvatarShape.poly(Color(0xFF7E7768), [46, 58, 54, 58, 50, 66]),
    AvatarShape.poly(Color(0xFFB0A894), [40, 75, 60, 75, 50, 83]),
  ]),
  AvatarDef('wolf', 'Wolf', [
    AvatarShape.poly(Color(0xFF7E7768), [24, 37, 30, 13, 44, 28]),
    AvatarShape.poly(Color(0xFF7E7768), [76, 37, 70, 13, 56, 28]),
    AvatarShape.poly(Color(0xFF0A0A0A), [29, 31, 32, 19, 40, 28]),
    AvatarShape.poly(Color(0xFF0A0A0A), [71, 31, 68, 19, 60, 28]),
    AvatarShape.poly(Color(0xFFD8D2C4), [24, 37, 76, 37, 78, 56, 64, 74, 50, 88, 36, 74, 22, 56]),
    AvatarShape.poly(Color(0xFFB0A894), [24, 37, 76, 37, 50, 51]),
    AvatarShape.poly(Color(0xFFF4EFE6), [22, 56, 40, 58, 36, 74]),
    AvatarShape.poly(Color(0xFFB0A894), [78, 56, 60, 58, 64, 74]),
    AvatarShape.poly(Color(0xFFF4EFE6), [40, 68, 60, 68, 50, 88]),
    AvatarShape.poly(Color(0xFF0A0A0A), [44, 78, 56, 78, 50, 85]),
    AvatarShape.poly(Color(0xFF0A0A0A), [33, 50, 42, 48, 37, 54]),
    AvatarShape.poly(Color(0xFF0A0A0A), [67, 50, 58, 48, 63, 54]),
  ]),
  AvatarDef('cat', 'Cat', [
    AvatarShape.poly(Color(0xFFD8D2C4), [26, 38, 28, 13, 46, 28]),
    AvatarShape.poly(Color(0xFFB0A894), [74, 38, 72, 13, 54, 28]),
    AvatarShape.poly(Color(0xFF7E7768), [31, 32, 32, 19, 42, 28]),
    AvatarShape.poly(Color(0xFF7E7768), [69, 32, 68, 19, 58, 28]),
    AvatarShape.poly(Color(0xFFF4EFE6), [26, 38, 74, 38, 76, 60, 62, 81, 38, 81, 24, 60]),
    AvatarShape.poly(Color(0xFFD8D2C4), [26, 38, 74, 38, 50, 51]),
    AvatarShape.poly(Color(0xFFB0A894), [24, 60, 42, 56, 38, 81]),
    AvatarShape.poly(Color(0xFFD8D2C4), [76, 60, 58, 56, 62, 81]),
    AvatarShape.poly(Color(0xFFF4EFE6), [42, 68, 58, 68, 50, 79]),
    AvatarShape.poly(Color(0xFF7E7768), [46, 70, 54, 70, 50, 75]),
    AvatarShape.poly(Color(0xFF0A0A0A), [33, 54, 42, 52, 37.5, 58.5]),
    AvatarShape.poly(Color(0xFF0A0A0A), [67, 54, 58, 52, 62.5, 58.5]),
    AvatarShape.line(Color(0xFF7E7768), 1.4, [30, 66, 16, 63]),
    AvatarShape.line(Color(0xFF7E7768), 1.4, [31, 70, 17, 71]),
    AvatarShape.line(Color(0xFF7E7768), 1.4, [70, 66, 84, 63]),
    AvatarShape.line(Color(0xFF7E7768), 1.4, [69, 70, 83, 71]),
  ]),
  AvatarDef('bear', 'Bear', [
    AvatarShape.circle(Color(0xFFB0A894), [28, 28], 10.5),
    AvatarShape.circle(Color(0xFF7E7768), [72, 28], 10.5),
    AvatarShape.circle(Color(0xFF7E7768), [28, 28], 5),
    AvatarShape.circle(Color(0xFF0A0A0A), [72, 28], 5),
    AvatarShape.poly(Color(0xFFD8D2C4), [26, 34, 74, 34, 78, 58, 64, 82, 36, 82, 22, 58]),
    AvatarShape.poly(Color(0xFFB0A894), [26, 34, 74, 34, 50, 48]),
    AvatarShape.poly(Color(0xFFB0A894), [22, 58, 40, 54, 36, 82]),
    AvatarShape.poly(Color(0xFFF4EFE6), [50, 57, 64, 63, 60, 78, 50, 83, 40, 78, 36, 63]),
    AvatarShape.poly(Color(0xFF0A0A0A), [44, 63, 56, 63, 50, 70]),
    AvatarShape.line(Color(0xFF0A0A0A), 1.6, [50, 70, 50, 76]),
    AvatarShape.circle(Color(0xFF0A0A0A), [38, 50], 2.9),
    AvatarShape.circle(Color(0xFF0A0A0A), [62, 50], 2.9),
  ]),
  AvatarDef('rabbit', 'Rabbit', [
    AvatarShape.poly(Color(0xFFD8D2C4), [37, 37, 31, 6, 45, 4, 47, 35]),
    AvatarShape.poly(Color(0xFFB0A894), [63, 37, 69, 6, 55, 4, 53, 35]),
    AvatarShape.poly(Color(0xFFB0A894), [39, 31, 36, 12, 43, 11, 44, 31]),
    AvatarShape.poly(Color(0xFF7E7768), [61, 31, 64, 12, 57, 11, 56, 31]),
    AvatarShape.poly(Color(0xFFF4EFE6), [30, 40, 70, 40, 74, 62, 60, 84, 40, 84, 26, 62]),
    AvatarShape.poly(Color(0xFFD8D2C4), [30, 40, 70, 40, 50, 52]),
    AvatarShape.poly(Color(0xFFB0A894), [26, 62, 44, 58, 40, 84]),
    AvatarShape.poly(Color(0xFFD8D2C4), [74, 62, 56, 58, 60, 84]),
    AvatarShape.poly(Color(0xFFF4EFE6), [43, 70, 57, 70, 50, 81]),
    AvatarShape.poly(Color(0xFF7E7768), [46, 71, 54, 71, 50, 76]),
    AvatarShape.circle(Color(0xFF0A0A0A), [39, 56], 2.9),
    AvatarShape.circle(Color(0xFF0A0A0A), [61, 56], 2.9),
    AvatarShape.poly(Color(0xFFF4EFE6), [46.5, 79, 53.5, 79, 53.5, 85, 46.5, 85]),
    AvatarShape.line(Color(0xFF7E7768), 1.2, [50, 79, 50, 85]),
  ]),
  AvatarDef('deer', 'Deer', [
    AvatarShape.poly(Color(0xFF7E7768), [35, 31, 27, 11, 31, 9, 39, 27]),
    AvatarShape.poly(Color(0xFF7E7768), [65, 31, 73, 11, 69, 9, 61, 27]),
    AvatarShape.poly(Color(0xFF7E7768), [30, 19, 19, 14, 20, 9, 32, 14]),
    AvatarShape.poly(Color(0xFF7E7768), [70, 19, 81, 14, 80, 9, 68, 14]),
    AvatarShape.poly(Color(0xFFD8D2C4), [31, 38, 15, 31, 21, 47]),
    AvatarShape.poly(Color(0xFFB0A894), [69, 38, 85, 31, 79, 47]),
    AvatarShape.poly(Color(0xFFF4EFE6), [34, 32, 66, 32, 62, 58, 56, 80, 50, 88, 44, 80, 38, 58]),
    AvatarShape.poly(Color(0xFFD8D2C4), [34, 32, 66, 32, 50, 46]),
    AvatarShape.poly(Color(0xFFB0A894), [38, 58, 48, 54, 44, 80]),
    AvatarShape.poly(Color(0xFFD8D2C4), [62, 58, 52, 54, 56, 80]),
    AvatarShape.poly(Color(0xFFF4EFE6), [43, 74, 57, 74, 50, 88]),
    AvatarShape.poly(Color(0xFF0A0A0A), [45, 80, 55, 80, 50, 86]),
    AvatarShape.circle(Color(0xFF0A0A0A), [42, 52], 2.7),
    AvatarShape.circle(Color(0xFF0A0A0A), [58, 52], 2.7),
  ]),
  AvatarDef('frog', 'Frog', [
    AvatarShape.circle(Color(0xFFD8D2C4), [34, 33], 9.5),
    AvatarShape.circle(Color(0xFFB0A894), [66, 33], 9.5),
    AvatarShape.poly(Color(0xFFF4EFE6), [22, 44, 78, 44, 80, 64, 64, 82, 36, 82, 20, 64]),
    AvatarShape.poly(Color(0xFFD8D2C4), [22, 44, 78, 44, 50, 57]),
    AvatarShape.poly(Color(0xFFB0A894), [20, 64, 40, 60, 36, 82]),
    AvatarShape.poly(Color(0xFFD8D2C4), [80, 64, 60, 60, 64, 82]),
    AvatarShape.circle(Color(0xFF0A0A0A), [34, 31], 3.8),
    AvatarShape.circle(Color(0xFF0A0A0A), [66, 31], 3.8),
    AvatarShape.line(Color(0xFF7E7768), 1.8, [34, 67, 42, 72, 50, 73.5, 58, 72, 66, 67]),
    AvatarShape.circle(Color(0xFF7E7768), [45, 61], 1.6),
    AvatarShape.circle(Color(0xFF7E7768), [55, 61], 1.6),
  ]),
  AvatarDef('elephant', 'Elephant', [
    AvatarShape.poly(Color(0xFFB0A894), [31, 29, 11, 39, 15, 67, 33, 71]),
    AvatarShape.poly(Color(0xFF7E7768), [69, 29, 89, 39, 85, 67, 67, 71]),
    AvatarShape.poly(Color(0xFFD8D2C4), [29, 37, 18, 44, 21, 62, 32, 64]),
    AvatarShape.poly(Color(0xFFB0A894), [71, 37, 82, 44, 79, 62, 68, 64]),
    AvatarShape.poly(Color(0xFFD8D2C4), [32, 25, 68, 25, 70, 52, 62, 74, 38, 74, 30, 52]),
    AvatarShape.poly(Color(0xFFB0A894), [32, 25, 68, 25, 50, 40]),
    AvatarShape.poly(Color(0xFFF4EFE6), [38, 66, 33, 79, 42, 72]),
    AvatarShape.poly(Color(0xFFF4EFE6), [62, 66, 67, 79, 58, 72]),
    AvatarShape.poly(Color(0xFFF4EFE6), [44, 51, 56, 51, 54, 83, 50, 88, 46, 83]),
    AvatarShape.poly(Color(0xFFD8D2C4), [50, 51, 56, 51, 54, 83, 50, 88]),
    AvatarShape.line(Color(0xFFB0A894), 1.4, [45.5, 63, 54.5, 63]),
    AvatarShape.line(Color(0xFFB0A894), 1.4, [46, 73, 54, 73]),
    AvatarShape.circle(Color(0xFF0A0A0A), [39, 45], 2.8),
    AvatarShape.circle(Color(0xFF0A0A0A), [61, 45], 2.8),
  ]),
  AvatarDef('lion', 'Lion', [
    AvatarShape.poly(Color(0xFF7E7768), [50, 8, 63, 20, 80, 20, 81, 38, 92, 50, 81, 63, 80, 81, 63, 82, 50, 94, 37, 82, 20, 81, 19, 63, 8, 50, 19, 38, 20, 20, 37, 20]),
    AvatarShape.poly(Color(0xFFB0A894), [50, 8, 63, 20, 50, 30]),
    AvatarShape.poly(Color(0xFFB0A894), [80, 20, 81, 38, 66, 36]),
    AvatarShape.poly(Color(0xFFB0A894), [92, 50, 81, 63, 72, 50]),
    AvatarShape.poly(Color(0xFFB0A894), [80, 81, 63, 82, 66, 66]),
    AvatarShape.poly(Color(0xFFB0A894), [50, 94, 37, 82, 50, 72]),
    AvatarShape.poly(Color(0xFFB0A894), [20, 81, 19, 63, 34, 66]),
    AvatarShape.poly(Color(0xFFB0A894), [8, 50, 19, 38, 28, 50]),
    AvatarShape.poly(Color(0xFFB0A894), [20, 20, 37, 20, 34, 36]),
    AvatarShape.poly(Color(0xFFF4EFE6), [34, 35, 66, 35, 68, 57, 58, 76, 42, 76, 32, 57]),
    AvatarShape.poly(Color(0xFFD8D2C4), [34, 35, 66, 35, 50, 47]),
    AvatarShape.poly(Color(0xFFF4EFE6), [42, 61, 58, 61, 50, 74]),
    AvatarShape.poly(Color(0xFF0A0A0A), [45, 62, 55, 62, 50, 67]),
    AvatarShape.circle(Color(0xFF0A0A0A), [41, 53], 2.8),
    AvatarShape.circle(Color(0xFF0A0A0A), [59, 53], 2.8),
  ]),
];

AvatarDef avatarById(String id) {
  for (final a in kAvatars) {
    if (a.id == id) return a;
  }
  return kAvatars.first;
}
