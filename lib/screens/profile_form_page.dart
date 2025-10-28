import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/screens/home_page.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCompletoController = TextEditingController();
  final _nombreUsuarioController = TextEditingController();
  final _curpController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _fechaNacimientoController = TextEditingController();
  final _comprobanteDomicilioController = TextEditingController();

  XFile? _profileImageFile;
  XFile? _ineImageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreCompletoController.dispose();
    _nombreUsuarioController.dispose();
    _curpController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _fechaNacimientoController.dispose();
    _comprobanteDomicilioController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    setState(() {
      _profileImageFile = pickedFile;
    });
  }

  Future<void> _pickIneImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    setState(() {
      _ineImageFile = pickedFile;
    });
  }

  Future<String?> _uploadImage(XFile? imageFile, String folderName) async {
    if (imageFile == null) return null;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final storageRef = FirebaseStorage.instance
        .ref()
        .child(folderName)
        .child('${user.uid}.jpg');

    try {
      final uploadTask = kIsWeb
          ? storageRef.putData(await imageFile.readAsBytes())
          : storageRef.putFile(File(imageFile.path));

      final snapshot = await uploadTask.whenComplete(() {});
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error al subir la imagen a Storage: $e');
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final profileImageUrl = await _uploadImage(
      _profileImageFile,
      'profile_pictures',
    );
    final ineImageUrl = await _uploadImage(_ineImageFile, 'ine_pictures');

    await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).set({
      'nombreCompleto': _nombreCompletoController.text,
      'nombreUsuario': _nombreUsuarioController.text,
      'email': _emailController.text,
      'curp': _curpController.text,
      'ine': ineImageUrl,
      'telefono': _phoneController.text,
      'fechaNacimiento': _fechaNacimientoController.text,
      'comprobanteDomicilio': _comprobanteDomicilioController.text,
      'profileImageUrl': profileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() {
      _isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Completar Perfil'),
        backgroundColor: kPrimaryColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildImagePicker(
                  onTap: _pickProfileImage,
                  imageFile: _profileImageFile,
                  label: 'Subir Foto de Perfil',
                  icon: Icons.camera_alt,
                  isCircle: true,
                ),
                const SizedBox(height: 30),
                _buildImagePicker(
                  onTap: _pickIneImage,
                  imageFile: _ineImageFile,
                  label: 'Subir INE',
                  icon: Icons.credit_card,
                  isCircle: false,
                ),
                const SizedBox(height: 30),
                _buildTextField(
                  _nombreCompletoController,
                  'Nombre Completo',
                  Icons.person,
                ),
                _buildTextField(
                  _nombreUsuarioController,
                  'Nombre de Usuario',
                  Icons.account_circle,
                ),
                _buildTextField(
                  _emailController,
                  'Correo Electrónico',
                  Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                _buildTextField(_curpController, 'CURP', Icons.description),
                _buildTextField(
                  _phoneController,
                  'Teléfono',
                  Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  _fechaNacimientoController,
                  'Fecha de Nacimiento',
                  Icons.calendar_today,
                  onTap: () async {
                    FocusScope.of(context).requestFocus(FocusNode());
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      _fechaNacimientoController.text =
                          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                    }
                  },
                ),
                _buildTextField(
                  _comprobanteDomicilioController,
                  'Comprobante de Domicilio',
                  Icons.home,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: kWhite)
                      : const Text(
                          'Guardar Perfil',
                          style: TextStyle(color: kWhite, fontSize: 18),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(color: kWhite),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: kLightGrey),
          prefixIcon: Icon(icon, color: kLightGrey),
          filled: true,
          fillColor: kDarkGrey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Por favor, introduce tu $label.';
          }
          return null;
        },
        onTap: onTap,
      ),
    );
  }

  Widget _buildImagePicker({
    required VoidCallback onTap,
    required XFile? imageFile,
    required String label,
    required IconData icon,
    required bool isCircle,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: isCircle ? 120 : 200,
            height: isCircle ? 120 : 150,
            decoration: BoxDecoration(
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              color: kAccentColor,
              borderRadius: isCircle ? null : BorderRadius.circular(10.0),
            ),
            child: imageFile != null
                ? ClipRRect(
                    borderRadius: isCircle
                        ? BorderRadius.circular(60.0)
                        : BorderRadius.circular(10.0),
                    child: kIsWeb
                        ? FutureBuilder<Uint8List>(
                            future: imageFile.readAsBytes(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                      ConnectionState.done &&
                                  snapshot.hasData) {
                                return Image.memory(
                                  snapshot.data!,
                                  fit: BoxFit.cover,
                                );
                              }
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          )
                        : Image.file(File(imageFile.path), fit: BoxFit.cover),
                  )
                : Icon(icon, size: isCircle ? 50 : 60, color: kWhite),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: kWhite)),
      ],
    );
  }
}
