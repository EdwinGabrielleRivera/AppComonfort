import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/models/tramite.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Para manejar la web
import 'dart:typed_data';

class JapaqReporteFormPage extends StatefulWidget {
  final Tramite tramite;
  const JapaqReporteFormPage({super.key, required this.tramite});

  @override
  State<JapaqReporteFormPage> createState() => _JapaqReporteFormPageState();
}

class _JapaqReporteFormPageState extends State<JapaqReporteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();

  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Position? _currentPosition;
  String _locationStatus = 'Buscando ubicación...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  // --- 1. Lógica de Geolocalización ---
  Future<void> _determinePosition() async {
    setState(() {
      _locationStatus = 'Buscando ubicación...';
      _currentPosition = null; // Reiniciar posición al buscar
    });

    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(
        () => _locationStatus = 'Servicios de ubicación deshabilitados.',
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _locationStatus = 'Permiso de ubicación denegado.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _locationStatus = 'Permiso denegado permanentemente.');
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15), // Añadir un límite de tiempo
      );
      setState(() {
        _currentPosition = position;
        _locationStatus =
            'Ubicación: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      });
    } catch (e) {
      setState(() {
        _currentPosition = null;
        _locationStatus =
            'Error al obtener ubicación. Toca el ícono de refrescar para intentar: ${e.toString().split(':')[0]}';
      });
    }
  }

  // --- 2. Lógica de Captura de Foto ---
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile;
      });
    }
  }

  // --- 3. Lógica de Subida y Reporte Final (CORREGIDA) ---
  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imageFile == null) {
      _showSnackBar(
        'Por favor, toma una fotografía de la fuga.',
        isError: true,
      );
      return;
    }

    // 🛑 CORRECCIÓN: Chequeo de nulidad de la posición antes de usarla.
    final Position? currentPosition = _currentPosition;
    if (currentPosition == null) {
      _showSnackBar(
        'No se pudo obtener la ubicación GPS. Intenta actualizarla antes de enviar.',
        isError: true,
      );
      // Detiene la ejecución si la posición es nula.
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final timestamp = DateTime.now();
      final reportId = '${user.uid}_${timestamp.millisecondsSinceEpoch}';
      String imageUrl = '';

      // 1. Subir la imagen a Firebase Storage
      final storageRef = FirebaseStorage.instance.ref().child(
        'reportes_japaq/$reportId.jpg',
      );

      UploadTask uploadTask;
      if (kIsWeb) {
        // Lógica para web
        final bytes = await _imageFile!.readAsBytes();
        uploadTask = storageRef.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        // Lógica para móvil
        uploadTask = storageRef.putFile(
          File(_imageFile!.path),
          SettableMetadata(contentType: 'image/jpeg'),
        );
      }

      final snapshot = await uploadTask.whenComplete(() {});
      imageUrl = await snapshot.ref.getDownloadURL();

      // 2. Obtener datos del usuario (para vincular la identidad)
      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      final userData = userDoc.data();

      // 3. Crear el documento de reporte en Firestore
      await FirebaseFirestore.instance
          .collection('reportes_japaq')
          .doc(reportId)
          .set({
            'tramiteId': widget.tramite.id,
            'title': widget.tramite.title,
            'userId': user.uid,
            'userName': userData?['nombreCompleto'] ?? 'Usuario Desconocido',
            'userPhone': userData?['telefono'] ?? 'N/A',
            // ✅ USO SEGURO: Usamos 'currentPosition' que garantizamos no es nula.
            'latitude': currentPosition.latitude,
            'longitude': currentPosition.longitude,
            'description': _descripcionController.text.trim(),
            'imageUrl': imageUrl,
            'timestamp': timestamp,
            'status': 'Pendiente',
          });

      _showSnackBar(
        '✅ Reporte enviado exitosamente. ¡Gracias por tu apoyo!',
        isError: false,
      );
      Navigator.of(context).pop(); // Regresar a la pantalla anterior
    } catch (e) {
      _showSnackBar('❌ Error al enviar el reporte: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tramite.title),
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kDarkBackground, kDarkSurface],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Ubicación de la Fuga'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: kPrimaryColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _locationStatus,
                        style: TextStyle(
                          color: _currentPosition == null
                              ? Colors.orange
                              : kLightText,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: kAccentText),
                      onPressed: _determinePosition,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _buildSectionTitle('Evidencia Fotográfica'),
                const SizedBox(height: 8),
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: kDarkInputFill,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kSecondaryColor, width: 2),
                        ),
                        child: _imageFile == null
                            ? const Center(
                                child: Icon(
                                  Icons.photo_camera,
                                  size: 60,
                                  color: kAccentText,
                                ),
                              )
                            : kIsWeb
                            ? FutureBuilder<Uint8List>(
                                future: _imageFile!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                          ConnectionState.done &&
                                      snapshot.hasData) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                      ),
                                    );
                                  }
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  File(_imageFile!.path),
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt, color: kWhite),
                        label: const Text('Tomar Foto'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: kWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                _buildSectionTitle('Descripción Adicional (Opcional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descripcionController,
                  maxLines: 4,
                  style: const TextStyle(color: kWhite),
                  decoration: InputDecoration(
                    hintText:
                        'Describe la gravedad o cualquier detalle relevante.',
                    hintStyle: const TextStyle(color: kAccentText),
                    filled: true,
                    fillColor: kDarkInputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Botón de Envío
                Center(
                  child: _isLoading
                      ? const CircularProgressIndicator(color: kPrimaryColor)
                      : ElevatedButton.icon(
                          onPressed: _submitReport,
                          icon: const Icon(Icons.send, color: kWhite),
                          label: const Text(
                            'Enviar Reporte',
                            style: TextStyle(fontSize: 18),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kSecondaryColor,
                            foregroundColor: kWhite,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.0),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: kLightText,
      ),
    );
  }
}
