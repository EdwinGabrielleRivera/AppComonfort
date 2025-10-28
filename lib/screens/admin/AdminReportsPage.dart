// admin_reports_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Asegúrate de importar tu archivo de constantes (kDarkBackground, kSecondaryColor, etc.)
import 'package:presidencia/utils/constants.dart';
// Importa el widget de la tarjeta que crearemos en el paso 2
import 'report_card.dart';
import 'package:presidencia/screens/tramites/poda_detail_history_page.dart';

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Reportes JAPAQ'),
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
      ),
      // 📌 STREAMBUILDER: Obtiene la lista en tiempo real
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            // POR ESTO (si quieres ver los trámites de Poda):
            .collection('tramites_poda')
            .orderBy('fechaSolicitud', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay reportes activos.',
                style: TextStyle(color: kLightText),
              ),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              // Llama a la tarjeta individual para mostrar cada reporte
              return ReportCard(reportId: doc.id, data: data);
            },
          );
        },
      ),
      backgroundColor: kDarkBackground,
    );
  }
}
