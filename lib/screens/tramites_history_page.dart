// tramites_history_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:presidencia/utils/constants.dart';
// ✅ IMPORTACIÓN AÑADIDA PARA NAVEGAR AL DETALLE
import 'package:presidencia/screens/tramites/poda_detail_history_page.dart';

class TramitesHistoryPage extends StatelessWidget {
  const TramitesHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Si el usuario no está logueado, redirigir o mostrar un mensaje
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Historial de Trámites',
            style: TextStyle(color: kWhite),
          ),
          backgroundColor: kPrimaryColor,
        ),
        body: const Center(
          child: Text(
            'Inicia sesión para ver tu historial.',
            style: TextStyle(color: kLightText, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Historial de Trámites',
          style: TextStyle(color: kWhite),
        ),
        backgroundColor: kPrimaryColor,
        foregroundColor: kWhite,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkBackground, kDarkSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('tramites_poda')
              .where('userId', isEqualTo: user.uid)
              .orderBy('fechaSolicitud', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimaryColor),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error al cargar: ${snapshot.error}',
                  style: const TextStyle(color: kLightText),
                ),
              );
            }

            final documents = snapshot.data?.docs ?? [];

            if (documents.isEmpty) {
              return const Center(
                child: Text(
                  'Aún no has enviado ninguna solicitud de Poda.',
                  style: TextStyle(color: kLightText, fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: documents.length,
              itemBuilder: (context, index) {
                final data = documents[index].data() as Map<String, dynamic>;
                final folio = data['folio'] ?? 'N/A';
                final status = data['status'] ?? 'Desconocido';
                final fecha = (data['fechaSolicitud'] as Timestamp?)?.toDate();

                return Card(
                  color: kDarkSurface,
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    leading: _getStatusIcon(status),
                    title: Text(
                      'Permiso de Poda: Folio $folio',
                      style: const TextStyle(
                        color: kWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estado: $status',
                          style: TextStyle(color: _getStatusColor(status)),
                        ),
                        if (fecha != null)
                          Text(
                            'Fecha: ${fecha.day}/${fecha.month}/${fecha.year}',
                            style: const TextStyle(
                              color: kLightText,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: kLightText,
                      size: 16,
                    ),
                    // ✅ LÓGICA DE NAVEGACIÓN AÑADIDA
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PodaDetailHistoryPage(requestData: data),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Funciones auxiliares para el estado
  Color _getStatusColor(String status) {
    status = status.toLowerCase();
    if (status.contains('aprobado') || status.contains('procede'))
      return Colors.green.shade400;
    if (status.contains('rechazo') || status.contains('no procede'))
      return Colors.red.shade400;
    if (status.contains('pendiente')) return Colors.orange.shade400;
    return kLightText;
  }

  Widget _getStatusIcon(String status) {
    status = status.toLowerCase();
    if (status.contains('aprobado') || status.contains('procede'))
      return Icon(Icons.check_circle, color: Colors.green.shade400);
    if (status.contains('rechazo') || status.contains('no procede'))
      return Icon(Icons.cancel, color: Colors.red.shade400);
    if (status.contains('pendiente'))
      return Icon(Icons.watch_later, color: Colors.orange.shade400);
    return const Icon(Icons.info_outline, color: kLightText);
  }
}
