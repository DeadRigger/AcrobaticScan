import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../utils/angle_utils.dart';
import '../utils/physics_utils.dart';

class PosePainter extends CustomPainter {
  PosePainter(this.poses, this.absoluteImageSize, this.rotation);

  final List<Pose> poses;
  final Size absoluteImageSize;
  final InputImageRotation rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = Colors.green;

    final leftPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.yellow;

    final rightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.blue;

    final comPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final globalComPaint = Paint()
      ..color = Colors.purple
      ..style = PaintingStyle.fill;

    for (final pose in poses) {
      pose.landmarks.forEach((_, landmark) {
        canvas.drawCircle(
            Offset(
              _translateX(landmark.x, rotation, size, absoluteImageSize),
              _translateY(landmark.y, rotation, size, absoluteImageSize),
            ),
            1,
            paint);
      });

      void paintLine(
          PoseLandmarkType type1, PoseLandmarkType type2, Paint paintType) {
        final landmark1 = pose.landmarks[type1];
        final landmark2 = pose.landmarks[type2];
        if (landmark1 != null && landmark2 != null) {
          canvas.drawLine(
              Offset(_translateX(landmark1.x, rotation, size, absoluteImageSize),
                  _translateY(landmark1.y, rotation, size, absoluteImageSize)),
              Offset(_translateX(landmark2.x, rotation, size, absoluteImageSize),
                  _translateY(landmark2.y, rotation, size, absoluteImageSize)),
              paintType);
        }
      }

      // Draw connections
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder, paint);
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, leftPaint);
      paintLine(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist, leftPaint);
      paintLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, rightPaint);
      paintLine(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist, rightPaint);
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, leftPaint);
      paintLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, rightPaint);
      paintLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paint);
      paintLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, leftPaint);
      paintLine(PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle, leftPaint);
      paintLine(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, rightPaint);
      paintLine(PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle, rightPaint);

      // Display angles
      _drawAngle(canvas, size, pose, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
      _drawAngle(canvas, size, pose, PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
      _drawAngle(canvas, size, pose, PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
      _drawAngle(canvas, size, pose, PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle);

      // Individual Center of Mass
      final com = PhysicsUtils.calculateCenterOfMass(pose);
      if (com != null) {
        canvas.drawCircle(
          Offset(_translateX(com.dx, rotation, size, absoluteImageSize),
              _translateY(com.dy, rotation, size, absoluteImageSize)),
          6.0,
          comPaint,
        );
      }
    }

    // Global Center of Mass
    final globalCom = PhysicsUtils.calculateGlobalCenterOfMass(poses);
    if (globalCom != null) {
      final translatedGlobalCom = Offset(
        _translateX(globalCom.dx, rotation, size, absoluteImageSize),
        _translateY(globalCom.dy, rotation, size, absoluteImageSize),
      );
      canvas.drawCircle(translatedGlobalCom, 10.0, globalComPaint);

      // Stability Check
      final stable = PhysicsUtils.isStable(poses, globalCom);
      final textSpan = TextSpan(
        text: stable ? 'STABLE' : 'UNSTABLE',
        style: TextStyle(
          color: stable ? Colors.green : Colors.red,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.black54,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(20, size.height - 60));
    }
  }

  void _drawAngle(Canvas canvas, Size size, Pose pose, PoseLandmarkType t1, PoseLandmarkType t2, PoseLandmarkType t3) {
    final p1 = pose.landmarks[t1];
    final p2 = pose.landmarks[t2];
    final p3 = pose.landmarks[t3];

    if (p1 != null && p2 != null && p3 != null) {
      final angle = AngleUtils.calculateAngle(p1, p2, p3);
      final textSpan = TextSpan(
        text: '${angle.toStringAsFixed(1)}°',
        style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(_translateX(p2.x, rotation, size, absoluteImageSize),
            _translateY(p2.y, rotation, size, absoluteImageSize)),
      );
    }
  }

  double _translateX(double x, InputImageRotation rotation, Size size, Size absoluteImageSize) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
        return x * size.width / absoluteImageSize.height;
      case InputImageRotation.rotation270deg:
        return size.width - x * size.width / absoluteImageSize.height;
      default:
        return x * size.width / absoluteImageSize.width;
    }
  }

  double _translateY(double y, InputImageRotation rotation, Size size, Size absoluteImageSize) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
      case InputImageRotation.rotation270deg:
        return y * size.height / absoluteImageSize.width;
      default:
        return y * size.height / absoluteImageSize.height;
    }
  }

  @override
  bool shouldRepaint(PosePainter oldDelegate) {
    return oldDelegate.poses != poses;
  }
}
