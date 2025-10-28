import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:presidencia/utils/constants.dart';

// ----------------------------------------------------
// NUEVA PÁGINA DE PERFIL DE USUARIO
// ----------------------------------------------------
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _buildProfileInfoItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kSecondaryColor, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: kPrimaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(color: kWhite, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        appBar: null, // No AppBar si no hay usuario
        body: Center(
          child: Text(
            'Usuario no autenticado',
            style: TextStyle(color: kWhite),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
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
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text(
                  'No se encontraron datos de perfil.',
                  style: TextStyle(color: kWhite),
                ),
              );
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: kDarkSurface,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CircleAvatar(
                          backgroundColor: kPrimaryColor,
                          radius: 50,
                          child: Icon(Icons.person, size: 60, color: kWhite),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildProfileInfoItem(
                        Icons.person,
                        'Nombre Completo',
                        userData['nombreCompleto'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.account_circle,
                        'Nombre de Usuario',
                        userData['nombreUsuario'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.email,
                        'Correo Electrónico',
                        userData['email'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.description,
                        'CURP',
                        userData['curp'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.credit_card,
                        'INE',
                        userData['ine'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.phone,
                        'Teléfono',
                        userData['telefono'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.calendar_today,
                        'Fecha de Nacimiento',
                        userData['fechaNacimiento'] ?? 'N/A',
                      ),
                      _buildProfileInfoItem(
                        Icons.home,
                        'Comprobante de Domicilio',
                        userData['comprobanteDomicilio'] ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
