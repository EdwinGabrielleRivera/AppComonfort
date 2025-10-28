import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';

class VideoCapturePage extends StatefulWidget {
  const VideoCapturePage({super.key});

  @override
  State<VideoCapturePage> createState() => _VideoCapturePageState();
}

class _VideoCapturePageState extends State<VideoCapturePage> {
  late CameraController _controller;
  late List<CameraDescription> _cameras;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(
      _cameras[0],
      ResolutionPreset.medium,
      enableAudio: true,
    );
    await _controller.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (!_controller.value.isInitialized) {
      return;
    }
    await _controller.startVideoRecording();
    setState(() {
      _isRecording = true;
    });
  }

  Future<void> _stopRecording() async {
    if (!_controller.value.isRecordingVideo) {
      return;
    }

    final videoFile = await _controller.stopVideoRecording();
    setState(() {
      _isRecording = false;
    });

    // Subir el video a Firebase Storage
    await _uploadVideo(videoFile);

    // Redirigir a la página de inicio
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/home');
    }
  }

  Future<void> _uploadVideo(XFile videoFile) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final videoRef = FirebaseStorage.instance
        .ref()
        .child('validation_videos')
        .child('${user.uid}.mp4');

    try {
      final uploadTask = videoRef.putFile(File(videoFile.path));
      await uploadTask.whenComplete(() {});
      print('Video subido correctamente!');
    } catch (e) {
      print('Error al subir el video: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si el controlador no está inicializado, muestra un indicador de carga
    if (!_controller.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Si el controlador está inicializado, muestra la vista de la cámara
    return Scaffold(
      appBar: AppBar(title: const Text('Validación de Identidad')),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          CameraPreview(_controller),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: FloatingActionButton(
              onPressed: _isRecording ? _stopRecording : _startRecording,
              child: Icon(_isRecording ? Icons.stop : Icons.videocam),
            ),
          ),
        ],
      ),
    );
  }
}
