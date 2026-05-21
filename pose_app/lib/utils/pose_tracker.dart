import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseTracker {
  static const double _moveThreshold = 15.0;
  DateTime? _startTime;
  Map<PoseLandmarkType, PoseLandmark>? _previousLandmarks;

  double calculateStaticDuration(List<Pose> poses) {
    if (poses.isEmpty) {
      _reset();
      return 0.0;
    }

    final currentLandmarks = poses.first.landmarks;
    if (_previousLandmarks == null || _startTime == null) {
      _previousLandmarks = currentLandmarks;
      _startTime = DateTime.now();
      return 0.0;
    }

    bool isMoving = false;
    for (var type in currentLandmarks.keys) {
      final p1 = currentLandmarks[type]!;
      final p2 = _previousLandmarks![type];

      if (p2 == null) continue;

      // Basic distance check for movement
      double dx = p1.x - p2.x;
      double dy = p1.y - p2.y;
      if ((dx * dx + dy * dy) > _moveThreshold * _moveThreshold) {
        isMoving = true;
        break;
      }
    }

    if (isMoving) {
      _reset();
      _previousLandmarks = currentLandmarks;
      _startTime = DateTime.now(); // Start timing after movement stopped/started again
      return 0.0;
    } else {
      _previousLandmarks = currentLandmarks;
      // Safety check for _startTime, though it should be initialized above
      final start = _startTime ?? DateTime.now();
      return DateTime.now().difference(start).inMilliseconds / 1000.0;
    }
  }

  void _reset() {
    _startTime = null;
    _previousLandmarks = null;
  }
}
