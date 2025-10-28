import 'package:flutter/material.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/models/tramite.dart';
import 'package:url_launcher/url_launcher.dart';

// 💡 NECESARIOS PARA LA LÓGICA CONDICIONAL Y FIREBASE
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:presidencia/screens/profile_form_page.dart';
import 'package:presidencia/screens/tramites/japaq_reporte_form_page.dart';

// ✅ IMPORTACIÓN AÑADIDA PARA PODA
import 'package:presidencia/screens/tramites/poda_form_page.dart';
import 'package:presidencia/utils/constants.dart';

// Esta página muestra los detalles de un trámite o servicio específico.
class TramiteDetailPage extends StatefulWidget {
  final Tramite tramite;

  const TramiteDetailPage({super.key, required this.tramite});

  @override
  State<TramiteDetailPage> createState() => _TramiteDetailPageState();
}

class _TramiteDetailPageState extends State<TramiteDetailPage> {
  // Función para abrir la URL del documento
  Future<void> _launchUrl() async {
    // Check if the URL has a protocol, if not, add https://
    String urlString = widget.tramite.documentUrl;
    if (!urlString.startsWith('http://') && !urlString.startsWith('https://')) {
      urlString = 'https://$urlString';
    }

    final Uri url = Uri.parse(urlString);

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el documento.')),
        );
      }
    }
  }

  // 💡 Lógica para mostrar los diferentes tipos de acción (descargar doc, abrir formulario, etc.)
  Widget _buildActionButton(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 1. Si es un servicio (solo enlace)
    if (widget.tramite.type == 'servicio') {
      return ElevatedButton.icon(
        onPressed: widget.tramite.documentUrl.isNotEmpty ? _launchUrl : null,
        icon: const Icon(Icons.open_in_new, color: kWhite),
        label: Text(
          widget.tramite.documentUrl.isNotEmpty
              ? 'Abrir Documento/Servicio'
              : 'Información No Disponible',
          style: const TextStyle(fontSize: 18),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: kSecondaryColor,
          foregroundColor: kWhite,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
        ),
      );
    }

    // 2. Si es un formulario, requiere login
    if (user == null) {
      return ElevatedButton(
        onPressed: () {
          // Lógica para ir a la página de login/registro
          // (Asumiendo que hay una ruta '/login' o similar)
          Navigator.of(context).pushNamed('/login');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: kSecondaryColor,
          foregroundColor: kWhite,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
        ),
        child: const Text(
          'Inicia Sesión para Iniciar Trámite',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    // 3. Lógica para los formularios interactivos (usuario logueado)
    return ElevatedButton.icon(
      onPressed: () {
        if (widget.tramite.type == 'reporte_japaq') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  JapaqReporteFormPage(tramite: widget.tramite),
            ),
          );
        } else if (widget.tramite.type == 'denuncia_animal') {
          // Asumiendo que tienes un formulario de Denuncia Animal creado
          // Navigator.of(context).push(
          //   MaterialPageRoute(
          //     builder: (context) => DenunciaAnimalFormPage(tramite: widget.tramite),
          //   ),
          // );
        }
        // ✅ AÑADIMOS LA CONDICIÓN PARA EL FORMULARIO DE PODA
        else if (widget.tramite.type == 'Poda-Automatizada') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PodaFormPage(tramite: widget.tramite),
            ),
          );
        } else {
          // Caso por defecto para cualquier otro formulario no especificado
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Formulario para ${widget.tramite.type} no implementado.',
              ),
            ),
          );
        }
      },
      icon: const Icon(Icons.send, color: kWhite),
      label: const Text(
        'Iniciar Trámite/Reporte',
        style: TextStyle(fontSize: 18),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryColor,
        foregroundColor: kWhite,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Reutilizamos el scaffold y la estructura original
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tramite.title),
        backgroundColor: kPrimaryColor,
        foregroundColor: kWhite,
      ),
      body: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [kBackgroundStart, kBackgroundEnd],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Área'),
                const SizedBox(height: 4),
                Text(
                  widget.tramite.area,
                  style: const TextStyle(fontSize: 16, color: kWhite),
                ),
                const SizedBox(height: 16),
                _buildSectionTitle('Descripción'),
                const SizedBox(height: 4),
                Text(
                  widget.tramite.description,
                  style: const TextStyle(fontSize: 16, color: kLightText),
                ),
                const SizedBox(height: 16),
                _buildSectionTitle('Requisitos'),
                const SizedBox(height: 8),
                // Lista de requisitos con un icono a la izquierda
                ...widget.tramite.requirements.map(
                  (requirement) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: kDarkBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              color: kPrimaryColor,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                requirement,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: kLightText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // 💡 EL BOTÓN DE ACCIÓN ES AHORA DINÁMICO
                _buildActionButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Función auxiliar para construir títulos de sección con estilo uniforme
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
