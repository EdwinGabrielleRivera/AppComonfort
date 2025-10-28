import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/models/tramite.dart';

// Esta página contendrá el formulario específico para el Permiso de Poda.

class PodaFormPage extends StatefulWidget {
  final Tramite tramite;
  const PodaFormPage({super.key, required this.tramite});

  @override
  State<PodaFormPage> createState() => _PodaFormPageState();
}

class _PodaFormPageState extends State<PodaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _edadController = TextEditingController();
  final _arbolesController = TextEditingController();
  final _motivoController = TextEditingController();
  final _especieController = TextEditingController();

  // Se eliminó: String? _selectedSexo;
  bool _isLoading = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _edadController.dispose();
    _arbolesController.dispose();
    _motivoController.dispose();
    _especieController.dispose();
    super.dispose();
  }

  // Lógica para enviar el reporte a Firestore
  Future<void> _submitPodaRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Se eliminó la validación de _selectedSexo

    setState(() {
      _isLoading = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Usuario no autenticado.')),
        );
      }
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // 1. Obtener la información del perfil para prellenar datos
      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      final userData = userDoc.data() ?? {};

      // 2. Generar un folio simple y fecha
      final now = DateTime.now();
      final folio =
          'PODA-${now.millisecondsSinceEpoch.toString().substring(5)}';

      // 3. Crear el documento del trámite
      await FirebaseFirestore.instance.collection('tramites_poda').add({
        'folio': folio,
        'fechaSolicitud': Timestamp.fromDate(now),
        'userId': user.uid,
        'email': user.email,
        'tramiteId': widget.tramite.id,
        'tramiteTitle': widget.tramite.title,
        'area': widget.tramite.area,

        // Datos del Solicitante (tomados de los campos del formulario)
        'nombreSolicitante': _nombreController.text.trim(),
        'direccion': _direccionController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'edad': int.tryParse(_edadController.text.trim()) ?? 0,
        // Se eliminó: 'sexo': _selectedSexo,

        // Datos específicos de la Poda
        'arbolesACortar': int.tryParse(_arbolesController.text.trim()) ?? 0,
        'motivoPoda': _motivoController.text.trim(),
        'especieArbol': _especieController.text.trim(),

        'status': 'Pendiente de Revisión',
      });

      if (mounted) {
        Navigator.pop(context); // Cierra el formulario
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Solicitud de Poda Folio $folio enviada con éxito.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar la solicitud: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Widget para construir un campo de texto con estilo oscuro
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: kWhite),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: kWhite),
          filled: true,
          fillColor: kDarkInputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: kSecondaryColor, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Permiso de Poda: ${widget.tramite.title}'),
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
              children: <Widget>[
                _buildSectionTitle('Datos del Solicitante'),
                const SizedBox(height: 15),

                // Nombre
                _buildTextField(
                  controller: _nombreController,
                  labelText: 'Nombre Completo',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingresa tu nombre.';
                    }
                    return null;
                  },
                ),

                // Dirección
                _buildTextField(
                  controller: _direccionController,
                  labelText: 'Dirección (Calle, Número, Colonia)',
                  validator: (value) =>
                      value!.isEmpty ? 'Ingresa tu dirección.' : null,
                ),

                // Teléfono
                _buildTextField(
                  controller: _telefonoController,
                  labelText: 'Teléfono',
                  keyboardType: TextInputType.phone,
                  validator: (value) => value!.isEmpty
                      ? 'Ingresa un teléfono de contacto.'
                      : null,
                ),

                // Edad (Ahora toma el ancho completo)
                _buildTextField(
                  controller: _edadController,
                  labelText: 'Edad',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty || int.tryParse(value) == null
                      ? 'Edad válida requerida.'
                      : null,
                ),

                // Se eliminó el Row con Edad y Sexo, y el Dropdown de Sexo.
                const SizedBox(height: 25),
                _buildSectionTitle('Detalles de la Poda'),
                const SizedBox(height: 15),

                // Cantidad de Árboles
                _buildTextField(
                  controller: _arbolesController,
                  labelText: 'Cantidad de Árboles a Podar',
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty ||
                          int.tryParse(value) == null ||
                          int.parse(value) <= 0
                      ? 'Ingresa una cantidad válida de árboles.'
                      : null,
                ),

                // Especie
                _buildTextField(
                  controller: _especieController,
                  labelText: 'Especie del Árbol (ej. Ficus, Fresno, Mezquite)',
                  validator: (value) =>
                      value!.isEmpty ? 'Ingresa la especie.' : null,
                ),

                // Motivo (Multilínea)
                _buildTextField(
                  controller: _motivoController,
                  labelText: 'Motivo de la Poda/Tala (Sé específico)',
                  maxLines: 4,
                  validator: (value) =>
                      value!.isEmpty ? 'Describe el motivo.' : null,
                ),

                const SizedBox(height: 30),

                // Botón de Envío
                Center(
                  child: _isLoading
                      ? const CircularProgressIndicator(color: kPrimaryColor)
                      : ElevatedButton.icon(
                          onPressed: _submitPodaRequest,
                          icon: const Icon(Icons.forest, color: kWhite),
                          label: const Text(
                            'Enviar Solicitud de Poda',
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
