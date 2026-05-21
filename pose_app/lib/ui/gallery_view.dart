import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../services/pose_detector_service.dart';
import '../utils/pose_tracker.dart';
import 'pose_painter.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  File? _image;
  File? _video;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();
  final PoseDetectorService _poseDetectorService = PoseDetectorService();
  final PoseTracker _poseTracker = PoseTracker();

  List<Pose> _poses = [];
  Size? _imageSize;
  double _staticDuration = 0;

  @override
  void dispose() {
    _videoController?.dispose();
    _poseDetectorService.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _videoController?.dispose();
      _videoController = null;
      _video = null;
      setState(() {
        _image = File(pickedFile.path);
        _poses = [];
        _staticDuration = 0;
      });
      _processImage(_image!);
    }
  }

  Future<void> _pickVideo() async {
    final pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      _image = null;
      _video = File(pickedFile.path);
      _videoController = VideoPlayerController.file(_video!)
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
          _videoController!.setLooping(true);
          _videoController!.addListener(_processVideoFrame);
        });
    }
  }

  void _processVideoFrame() async {
    if (_videoController == null || !_videoController!.value.isInitialized) return;
    // Note: In a real app, extracting frames from VideoPlayer for ML Kit is complex
    // and usually requires a different approach (like a platform plugin).
    // For this boilerplate, we'll focus on the UI and static tracking logic.
    // In a production app, you might use 'ffmpeg_kit_flutter' to extract frames.
  }

  Future<void> _processImage(File file) async {
    final inputImage = InputImage.fromFile(file);

    // To get image size for the painter
    final decodedImage = await decodeImageFromList(file.readAsBytesSync());
    _imageSize = Size(decodedImage.width.toDouble(), decodedImage.height.toDouble());

    final poses = await _poseDetectorService.processImage(inputImage);
    setState(() {
      _poses = poses;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gallery Pose Detection')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(onPressed: _pickImage, child: const Text('Pick Image')),
              ElevatedButton(onPressed: _pickVideo, child: const Text('Pick Video')),
            ],
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_image != null) Image.file(_image!),
                if (_videoController != null && _videoController!.value.isInitialized)
                  AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: VideoPlayer(_videoController!),
                  ),
                if (_poses.isNotEmpty && _imageSize != null)
                  CustomPaint(
                    painter: PosePainter(_poses, _imageSize!, InputImageRotation.rotation0deg),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
