import 'dart:ui';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PhysicsUtils {
  /// Calculates the Center of Mass for a single pose.
  /// Simplification: Average of all landmarks.
  static Offset? calculateCenterOfMass(Pose pose) {
    if (pose.landmarks.isEmpty) return null;

    double sumX = 0;
    double sumY = 0;
    int count = 0;

    for (var landmark in pose.landmarks.values) {
      sumX += landmark.x;
      sumY += landmark.y;
      count++;
    }

    return Offset(sumX / count, sumY / count);
  }

  /// Calculates the Global Center of Mass for multiple poses.
  static Offset? calculateGlobalCenterOfMass(List<Pose> poses) {
    if (poses.isEmpty) return null;

    double sumX = 0;
    double sumY = 0;
    int totalLandmarks = 0;

    for (var pose in poses) {
      for (var landmark in pose.landmarks.values) {
        sumX += landmark.x;
        sumY += landmark.y;
        totalLandmarks++;
      }
    }

    if (totalLandmarks == 0) return null;
    return Offset(sumX / totalLandmarks, sumY / totalLandmarks);
  }

  /// Evaluates stability.
  /// A simple heuristic: check if the global CoM's X-coordinate is within the
  /// horizontal bounds of the lowest landmarks (assumed to be the base of support).
  static bool isStable(List<Pose> poses, Offset? globalCoM) {
    if (poses.isEmpty || globalCoM == null) return true;

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    // Find the 'ground' points - essentially the landmarks with the highest Y value (lowest on screen)
    for (var pose in poses) {
      for (var landmark in pose.landmarks.values) {
        if (landmark.y > maxY - 50) { // Look at points near the bottom
          if (landmark.x < minX) minX = landmark.x;
          if (landmark.x > maxX) maxX = landmark.x;
        }
        if (landmark.y > maxY) maxY = landmark.y;
      }
    }

    // If CoM is horizontally between the outermost support points, it's 'stable'
    return globalCoM.dx >= minX && globalCoM.dx <= maxX;
  }
}
