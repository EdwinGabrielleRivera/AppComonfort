import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Asegúrate de que esta ruta sea correcta para tus constantes
import 'package:presidencia/utils/constants.dart';

class PodaAdminPage extends StatelessWidget {
  const PodaAdminPage({super.key});

  // Función para cambiar el estado del trámite en Firestore
  Future<void> _updateStatus(
    BuildContext context,
    String tramiteId,
    String newStatus,
    String? comments,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('tramites_poda')
          .doc(tramiteId)
          .update({
            'status': newStatus,
            'comentariosEcologia': comments ?? 'Sin comentarios.',
            'fechaActualizacion': FieldValue.serverTimestamp(),
          });
      if (context.mounted) {
        Navigator.pop(context); // Cierra el diálogo
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Trámite Folio $tramiteId actualizado a $newStatus.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
      }
    }
  }

  // Muestra el diálogo de gestión de estado (Aprobar/Rechazar)
  void _showStatusDialog(BuildContext context, DocumentSnapshot doc) {
    TextEditingController commentsController = TextEditingController();
    final data = doc.data() as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Gestionar Folio: ${data['folio']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Solicitante: ${data['nombreSolicitante']}'),
              const SizedBox(height: 10),
              TextField(
                controller: commentsController,
                decoration: const InputDecoration(
                  labelText: 'Comentarios de Revisión',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            // Botón Rechazar
            TextButton(
              onPressed: () => _updateStatus(
                context,
                doc.id,
                'Rechazado',
                commentsController.text,
              ),
              child: const Text(
                'Rechazar',
                style: TextStyle(color: Colors.red),
              ),
            ),
            // Botón Aprobar
            ElevatedButton(
              onPressed: () => _updateStatus(
                context,
                doc.id,
                'Aprobado',
                commentsController.text,
              ),
              child: const Text('Aprobar'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración (Ecología)'),
        backgroundColor: Colors.green.shade800,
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
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('tramites_poda')
              // 💡 CORRECCIÓN CLAVE: Coincidencia exacta con tu BD
              .where('area', isEqualTo: 'Dirección de Ecología')
              .orderBy('fechaSolicitud', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No hay solicitudes de Poda para Ecología.',
                  style: TextStyle(color: kWhite),
                ),
              );
            }

            return ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] ?? 'N/A';

                Color statusColor;
                switch (status) {
                  case 'Pendiente de Revisión':
                    statusColor = Colors.orange;
                    break;
                  case 'Aprobado':
                    statusColor = Colors.green;
                    break;
                  case 'Rechazado':
                    statusColor = Colors.red;
                    break;
                  default:
                    statusColor = kWhite;
                }

                return ListTile(
                  leading: Icon(Icons.description, color: statusColor),
                  title: Text(
                    'Folio: ${data['folio']}',
                    style: const TextStyle(
                      color: kWhite,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Solicitante: ${data['nombreSolicitante']}\nEstado: $status',
                    style: const TextStyle(color: kLightText),
                  ),
                  trailing: const Icon(Icons.edit, color: kWhite),
                  onTap: () => _showStatusDialog(context, doc),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
