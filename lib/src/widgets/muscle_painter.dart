import 'package:flutter/material.dart';
import 'package:muscle_selector/muscle_selector.dart';
import 'package:muscle_selector/src/size_controller.dart';
import 'package:muscle_selector/src/parser.dart';
class MusclePainter extends CustomPainter {
  final Muscle muscle;
  final Set<Muscle> selectedMuscles;
  final Color? strokeColor;
  final Map<String, Color>? colorsByMuscleId;
  final Map<String, Color>? groupColors;
  final Color? fallbackSelectedColor;

  final sizeController = SizeController.instance;

  double _scale = 1.0;

  MusclePainter({
    required this.muscle,
    required this.selectedMuscles,
    this.colorsByMuscleId,
    this.groupColors,
    this.fallbackSelectedColor,
    this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = strokeColor ?? Colors.black
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    _scale = sizeController.calculateScale(size);
    canvas.scale(_scale);

    final bool isSelected =
        selectedMuscles.any((selected) => selected.id == muscle.id);

    if (isSelected) {
      Color? fillColor = colorsByMuscleId?[muscle.id];
      if (fillColor == null && groupColors != null) {
        final group = Parser.muscleGroups.entries.firstWhere(
          (entry) => entry.value.contains(muscle.id),
          orElse: () => const MapEntry('', []),
        );

        if (group.key.isNotEmpty &&
            groupColors!.containsKey(group.key)) {
          fillColor = groupColors![group.key]!;
        }
      }
      fillColor ??= fallbackSelectedColor ?? Colors.blueAccent;

      final paintFill = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;

      canvas.drawPath(muscle.path, paintFill);
    }

    canvas.drawPath(muscle.path, pen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
  @override
  bool hitTest(Offset position) {
    double inverseScale = sizeController.inverseOfScale(_scale);
    return muscle.path.contains(position.scale(inverseScale, inverseScale));
  }
}
