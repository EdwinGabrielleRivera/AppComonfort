import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/screens/profile_page.dart';
import 'package:presidencia/screens/tramites/tramites_list_page.dart';
// ✅ NUEVA IMPORTACIÓN REQUERIDA
import 'package:presidencia/screens/tramites_history_page.dart';
// Importa la página de administración de Ecología
// Cambia 'AdminReportsPage.dart' por 'poda_admin_page.dart'
import 'package:presidencia/screens/admin/PodaAdminPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Guardamos el Future en una variable de estado.
  late Future<DocumentSnapshot> _userFuture;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    // Se inicializa el Future solo una vez cuando el widget se crea.
    if (user != null) {
      _userFuture = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
    }
  }

  // --- Función de Logout (sin cambios) ---
  Future<void> _logout() async {
    // ...
  }

  // --- Widget de Drawer unificado (sin cambios) ---
  Widget _buildAppDrawer(Map<String, dynamic>? userData) {
    final user = FirebaseAuth.instance.currentUser;

    // ... (Tu lógica actual del Drawer)

    // Retorna el Drawer para invitado si no está logueado
    if (user == null) {
      return Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text(
                'Invitado',
                style: TextStyle(fontWeight: FontWeight.bold, color: kWhite),
              ),
              accountEmail: const Text(
                'Inicia sesión',
                style: TextStyle(color: Colors.white70),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: kWhite,
                child: Icon(Icons.person_off, size: 60, color: kPrimaryColor),
              ),
              decoration: const BoxDecoration(color: kDarkBackground),
            ),
            // Opciones de invitado:
            ListTile(
              leading: const Icon(Icons.description, color: kSecondaryColor),
              title: const Text(
                'Trámites y Servicios',
                style: TextStyle(color: Colors.black),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TramitesListPage(),
                  ),
                );
              },
            ),
          ],
        ),
      );
    }

    // Si está logueado, construimos el Drawer completo.
    final userName = userData?['nombreCompleto'] ?? user.email ?? 'Usuario';
    final userEmail = user.email ?? 'Correo no disponible';
    final profileImageUrl = userData?['profileImageUrl'] as String?;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // ... (Resto del UserAccountsDrawerHeader)
          UserAccountsDrawerHeader(
            accountName: Text(
              userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: kWhite,
              ),
            ),
            accountEmail: Text(
              userEmail,
              style: const TextStyle(color: Colors.white70),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: kWhite,
              backgroundImage:
                  (profileImageUrl != null && profileImageUrl.isNotEmpty)
                  ? NetworkImage(profileImageUrl) as ImageProvider
                  : null,
              child: (profileImageUrl == null || profileImageUrl.isEmpty)
                  ? const Icon(Icons.person, size: 60, color: kPrimaryColor)
                  : null,
            ),
            decoration: const BoxDecoration(color: kDarkBackground),
          ),

          // Lista de opciones del menú (Trámites y Servicios, Mi Perfil, etc.)
          ListTile(
            leading: const Icon(Icons.description, color: kSecondaryColor),
            title: const Text(
              'Trámites y Servicios',
              style: TextStyle(color: Colors.black),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TramitesListPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.person, color: kSecondaryColor),
            title: const Text(
              'Mi Perfil',
              style: TextStyle(color: Colors.black),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.report, color: kSecondaryColor),
            title: const Text(
              'Reportes',
              style: TextStyle(color: Colors.black),
            ),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Navegando a la sección de Reportes'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: kSecondaryColor),
            title: const Text(
              'Tramites Pendientes ',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pop(context); // Cerrar el Drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TramitesHistoryPage(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: kSecondaryColor),
            title: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.black),
            ),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Si el usuario no está logueado
      return Scaffold(
        appBar: AppBar(
          title: const Text('Municipio De Comonfort'),
          centerTitle: true,
          backgroundColor: kSecondaryColor,
          foregroundColor: kWhite,
        ),
        drawer: _buildAppDrawer(null),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Municipio De Comonfort'),
        centerTitle: true,
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
      ),
      // Drawer: Se mantiene igual
      drawer: FutureBuilder<DocumentSnapshot>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Drawer(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              !snapshot.data!.exists) {
            return _buildAppDrawer(null);
          }
          final userData = snapshot.data!.data() as Map<String, dynamic>;
          return _buildAppDrawer(userData);
        },
      ),
      backgroundColor: kDarkBackground,
      // 💡 MODIFICACIÓN CLAVE: El cuerpo de la aplicación ahora es condicional
      body: FutureBuilder<DocumentSnapshot>(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimaryColor),
            );
          }

          String role = 'ciudadano'; // Rol por defecto es ciudadano
          if (snapshot.hasData && snapshot.data!.exists) {
            final userData = snapshot.data!.data() as Map<String, dynamic>;
            role =
                userData['rol'] ?? 'ciudadano'; // Obtiene el rol de Firestore
          }

          // Navegación condicional basada en el rol
          if (role == 'ecologia') {
            // Si el usuario tiene el rol 'ecologia', muestra el panel de administración
            return const PodaAdminPage();
          } else {
            // Para cualquier otro rol (incluido 'ciudadano'), muestra la lista de trámites
            return const TramitesListPage();
          }
        },
      ),
    );
  }
}
