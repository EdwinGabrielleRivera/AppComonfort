// Archivo: presidencia/models/tramite.dart

class Tramite {
  final String id;
  final String title;
  final String description;
  final List<String> requirements;
  final String documentUrl;
  final String area;
  final String type; // 💡 ¡AGREGAR ESTE CAMPO!

  const Tramite({
    required this.id,
    required this.title,
    required this.description,
    required this.requirements,
    required this.documentUrl,
    required this.area,
    required this.type, // 💡 AGREGAR AL CONSTRUCTOR
  });

  // Método de fábrica para crear una instancia desde un mapa de Firestore
  factory Tramite.fromFirestore(Map<String, dynamic> data, String id) {
    return Tramite(
      id: id,
      title: data['title'] ?? 'Sin título',
      description: data['description'] ?? 'Sin descripción',
      // Convertir la lista de requisitos, asegurándose de que es List<String>
      requirements: List<String>.from(data['requirements'] ?? []),
      documentUrl: data['documentUrl'] ?? '',
      area: data['area'] ?? 'General',
      type: data['type'] ?? 'Servicio', // 💡 Mapear el nuevo campo 'type'
    );
  }
}
