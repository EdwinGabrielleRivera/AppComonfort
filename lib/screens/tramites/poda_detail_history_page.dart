import 'package:flutter/material.dart';
import 'package:presidencia/utils/constants.dart';

class PodaDetailHistoryPage extends StatelessWidget {
  // Usamos Map<String, dynamic> para recibir los datos del trámite
  final Map<String, dynamic> requestData;

  const PodaDetailHistoryPage({super.key, required this.requestData});

  // Widget auxiliar para mostrar los pares clave-valor del trámite
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: kLightText,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: kWhite, fontSize: 16)),
        ],
      ),
    );
  }

  // Define el color de la etiqueta de estado
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pendiente de Revisión':
        return Colors.orange;
      case 'Aprobado':
        return Colors.green;
      case 'Rechazado':
        return Colors.red;
      default:
        return kLightText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String status = requestData['status'] ?? 'Desconocido';
    final String folio = requestData['folio'] ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalle de Folio: $folio'),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Sección de Estado ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Estado del Trámite:',
                    style: TextStyle(
                      fontSize: 18,
                      color: kLightText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Chip(
                    label: Text(
                      status,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: _getStatusColor(status),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ],
              ),
              const Divider(color: kWhite),

              // --- Datos del Solicitante ---
              const Text(
                'Datos del Solicitante',
                style: TextStyle(
                  fontSize: 18,
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                'Nombre',
                requestData['nombreSolicitante'] ?? 'N/A',
              ),
              _buildDetailRow('Dirección', requestData['direccion'] ?? 'N/A'),
              _buildDetailRow('Teléfono', requestData['telefono'] ?? 'N/A'),
              _buildDetailRow(
                'Edad/Sexo',
                '${requestData['edad'] ?? 'N/A'} años / ${requestData['sexo'] ?? 'N/A'}',
              ),

              const SizedBox(height: 20),

              // --- Datos Específicos de la Poda ---
              const Text(
                'Detalles de la Poda',
                style: TextStyle(
                  fontSize: 18,
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                'Cant. Árboles',
                (requestData['arbolesACortar'] ?? 0).toString(),
              ),
              _buildDetailRow('Especie', requestData['especieArbol'] ?? 'N/A'),
              _buildDetailRow('Motivo', requestData['motivoPoda'] ?? 'N/A'),
            ],
          ),
        ),
      ),
    );
  }
}
