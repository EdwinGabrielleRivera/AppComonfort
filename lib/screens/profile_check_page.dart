import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:presidencia/screens/home_page.dart';
import 'package:presidencia/screens/profile_form_page.dart';

// Nueva página intermedia para verificar si el perfil está completo.
class ProfileCheckPage extends StatelessWidget {
  const ProfileCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userData = snapshot.data?.data() as Map<String, dynamic>?;

        // Si el documento existe y contiene el campo 'nombreCompleto', el perfil está completo.
        if (snapshot.hasData &&
            snapshot.data!.exists &&
            userData != null &&
            userData.containsKey('nombreCompleto')) {
          return const HomePage();
        } else {
          // Si el perfil no está completo, mostramos la página de formulario.
          return const ProfileFormPage();
        }
      },
    );
  }
}
