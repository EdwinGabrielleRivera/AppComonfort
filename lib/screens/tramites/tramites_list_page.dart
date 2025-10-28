import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/models/tramite.dart';
import 'package:presidencia/screens/tramites/tramite_detail_page.dart';

// Este archivo contiene las clases para la lista de dependencias con imágenes y los trámites de cada área.

// Clase para la lista de dependencias con imágenes.
class TramitesListPage extends StatefulWidget {
  const TramitesListPage({super.key});

  @override
  State<TramitesListPage> createState() => _TramitesListPageState();
}

class _TramitesListPageState extends State<TramitesListPage> {
  // Controlador para el campo de búsqueda
  final TextEditingController _searchController = TextEditingController();
  // Variable para guardar el texto de búsqueda actual
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    // Escucha los cambios en el texto del controlador de búsqueda
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mapa que asocia cada área con su ícono de Material.
    // ¡Asegúrate de que estas claves coincidan exactamente con los valores en tu base de datos de Firestore!
    final Map<String, IconData> areaIcons = {
      'Contraloría': Icons.balance,
      'Direccion de Ecologia': Icons.eco,
      'catastro': Icons.map,
      'Direccion de Obras Publicas': Icons.construction,
      'Recursos Humanos': Icons.people,
      'Finanzas': Icons.monetization_on,
      'Desarrollo Social': Icons.handshake,
      'General': Icons.folder,
      'Servicios Municipales ': Icons.assured_workload,
      'Japac': Icons.water_drop,
      // Agrega más dependencias y sus íconos aquí
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trámites y Servicios'),
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar trámites...',
                hintStyle: const TextStyle(color: kWhite),
                prefixIcon: const Icon(Icons.search, color: kWhite),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: kDarkSurface,
              ),
              style: const TextStyle(color: kWhite),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kDarkBackground, kDarkSurface],
          ),
        ),
        // StreamBuilder para obtener los trámites de la base de datos
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('tramites').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Error al cargar los trámites',
                  style: TextStyle(color: kWhite),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No hay trámites disponibles.',
                  style: TextStyle(color: kWhite),
                  textAlign: TextAlign.center,
                ),
              );
            }

            // Filtra los trámites en base al texto de búsqueda
            final filteredDocs = snapshot.data!.docs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final title = data['title']?.toString().toLowerCase() ?? '';
              final area = data['area']?.toString().toLowerCase() ?? '';
              final searchTextLower = _searchText.toLowerCase();

              return title.contains(searchTextLower) ||
                  area.contains(searchTextLower);
            }).toList();

            // Obtiene una lista de áreas únicas de los documentos filtrados
            final Set<String> areas = filteredDocs
                .map<String>(
                  (doc) =>
                      (doc.data() as Map<String, dynamic>)['area'] ?? 'General',
                )
                .toSet();

            final List<String> uniqueAreas = areas.toList();

            if (filteredDocs.isEmpty) {
              return const Center(
                child: Text(
                  'No se encontraron trámites que coincidan con la búsqueda.',
                  style: TextStyle(color: kWhite),
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Dependencias',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kWhite,
                    ),
                  ),
                ),
                // Contenedor para la lista de desplazamiento horizontal con altura fija
                SizedBox(
                  height: 200, // Altura fija para la lista horizontal
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: uniqueAreas.length,
                    itemBuilder: (context, index) {
                      final area = uniqueAreas[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AreaDetailPage(area: area),
                            ),
                          );
                        },
                        child: Container(
                          width: 150,
                          margin: const EdgeInsets.only(left: 16.0),
                          child: Card(
                            color: kDarkSurface,
                            elevation: 4.0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.0),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  areaIcons[area] ?? Icons.location_city,
                                  color: kPrimaryColor,
                                  size: 60.0,
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: Text(
                                    area,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: kWhite,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Trámites Disponibles',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kWhite,
                    ),
                  ),
                ),
                // Contenedor para la lista de desplazamiento vertical
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      final tramiteData =
                          filteredDocs[index].data() as Map<String, dynamic>;
                      // La línea duplicada ha sido ELIMINADA.

                      // Creación de Tramite con 'type' y sin 'iconPath'
                      final tramite = Tramite(
                        id: filteredDocs[index].id,
                        title: tramiteData['title'] ?? 'Sin título',
                        description:
                            tramiteData['description'] ?? 'Sin descripción',
                        requirements: List<String>.from(
                          tramiteData['requirements'] ?? [],
                        ),
                        area: tramiteData['area'] ?? 'General',
                        documentUrl: tramiteData['documentUrl'] ?? '',
                        type:
                            tramiteData['type'] ??
                            'Servicio', // ✅ CORREGIDO: Añadimos 'type'
                      );

                      return ListTile(
                        leading: const Icon(Icons.description, color: kWhite),
                        title: Text(
                          tramite.title,
                          style: const TextStyle(color: kLightText),
                        ),
                        subtitle: Text(
                          tramite.description,
                          style: const TextStyle(color: kWhite),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  TramiteDetailPage(tramite: tramite),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Nueva página para mostrar los trámites de un área específica
class AreaDetailPage extends StatelessWidget {
  final String area;

  const AreaDetailPage({super.key, required this.area});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trámites de $area'),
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
        child: StreamBuilder<QuerySnapshot>(
          // Consulta a Firestore para obtener solo los trámites de esta área
          stream: FirebaseFirestore.instance
              .collection('tramites')
              .where('area', isEqualTo: area)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Error al cargar los trámites',
                  style: TextStyle(color: kWhite),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No hay trámites para esta área.',
                  style: TextStyle(color: kWhite),
                ),
              );
            }

            final tramites = snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              // Creación de Tramite con 'type' y sin 'iconPath'
              return Tramite(
                id: doc.id,
                title: data['title'] ?? 'Sin título',
                description: data['description'] ?? 'Sin descripción',
                requirements: List<String>.from(data['requirements'] ?? []),
                area: data['area'] ?? 'General',
                documentUrl: data['documentUrl'] ?? '',
                type:
                    data['type'] ?? 'Servicio', // ✅ CORREGIDO: Añadimos 'type'
              );
            }).toList();

            return ListView.builder(
              itemCount: tramites.length,
              itemBuilder: (context, index) {
                final tramite = tramites[index];
                return ListTile(
                  leading: const Icon(Icons.description, color: kWhite),
                  title: Text(
                    tramite.title,
                    style: const TextStyle(color: kLightText),
                  ),
                  subtitle: Text(
                    tramite.description,
                    style: const TextStyle(color: kWhite),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            TramiteDetailPage(tramite: tramite),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
