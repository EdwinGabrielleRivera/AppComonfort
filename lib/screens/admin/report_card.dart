// report_card.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
// Asegúrate de que las rutas sean correctas para tu proyecto
import 'package:presidencia/utils/constants.dart';

class ReportCard extends StatelessWidget {
  final String reportId;
  final Map<String, dynamic> data;

  const ReportCard({required this.reportId, required this.data, super.key});

  // 1. FUNCIÓN PARA ACTUALIZAR EL ESTADO (Firestore Update)
  Future<void> _updateStatus(String newStatus, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('reportes_japaq')
          .doc(reportId)
          .update({'status': newStatus});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Estado actualizado a: $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // 2. FUNCIÓN PARA ABRIR EL MAPA (Google Maps)
  void _openMap(BuildContext context) async {
    final lat = data['latitude'];
    final lon = data['longitude'];

    if (lat == null || lon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coordenadas no disponibles.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // URL para abrir Google Maps
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir Google Maps.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Helper para asignar color al estado
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pendiente':
        return Colors.redAccent;
      case 'En Proceso':
        return Colors.orangeAccent;
      case 'Resuelto':
        return Colors.greenAccent;
      default:
        return kLightText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = data['status'] ?? 'Pendiente';
    final imageUrl = data['imageUrl'] ?? '';

    return Card(
      color: kDarkInputFill,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title'] ?? 'Reporte sin título',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kPrimaryColor,
              ),
            ),
            const Divider(color: kAccentText),
            _buildInfoRow('Usuario', data['userName'] ?? 'Desconocido'),
            _buildInfoRow(
              'Descripción',
              data['description'] ?? 'Sin descripción',
            ),
            _buildInfoRow(
              'Lat/Lon',
              '${data['latitude']?.toStringAsFixed(6) ?? 'N/A'} / ${data['longitude']?.toStringAsFixed(6) ?? 'N/A'}',
            ),

            if (imageUrl.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Image.network(
                    imageUrl,
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            const Divider(color: kAccentText),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Botón para abrir el mapa
                ElevatedButton.icon(
                  onPressed: () => _openMap(context),
                  icon: const Icon(Icons.map, color: kWhite),
                  label: const Text('Ver en Mapa'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: kWhite,
                  ),
                ),
                // Dropdown para cambiar el estado
                DropdownButton<String>(
                  value: status,
                  dropdownColor: kDarkSurface,
                  style: const TextStyle(color: kLightText),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      _updateStatus(newValue, context);
                    }
                  },
                  items: <String>['Pendiente', 'En Proceso', 'Resuelto']
                      .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value,
                            style: TextStyle(
                              color: _getStatusColor(value),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper para mostrar la información en filas
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: kLightText,
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: kWhite)),
          ),
        ],
      ),
    );
  }
}
