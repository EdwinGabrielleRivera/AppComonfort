import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Importa las opciones de configuración de Firebase generadas automáticamente.
import 'package:presidencia/firebase_options.dart';

// Definición de colores como constantes para mejor organización.
const Color kPrimaryColor = Color(0xFFC8A165);
const Color kSecondaryColor = Color(0xFFB4905F);
const Color kDarkBackground = Color(0xFF1C1C1C);
const Color kDarkSurface = Color(0xFF2C2C2C);
const Color kDarkInputFill = Color(0xFF3C3C3C);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightText = Color(0xFFE0E0E0);
const Color kAccentText = Color(0xFFB4905F);

// Punto de entrada principal de la aplicación.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const MyApp());
  } catch (e) {
    debugPrint('Error al inicializar Firebase: $e');
    runApp(ErrorApp(errorMessage: e.toString()));
  }
}

// Widget para mostrar un error de inicialización de Firebase.
class ErrorApp extends StatelessWidget {
  final String errorMessage;
  const ErrorApp({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error: No se pudo conectar a Firebase.\n\nDetalle del error:\n$errorMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

// Clase principal de la aplicación.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login y Dashboard',
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFFC8A165, <int, Color>{
            50: Color(0xFFFFF8E1),
            100: Color(0xFFFFECB3),
            200: Color(0xFFFFE082),
            300: Color(0xFFFFD54F),
            400: Color(0xFFFFCA28),
            500: kPrimaryColor,
            600: Color(0xFFB9945B),
            700: Color(0xFFA5854C),
            800: Color(0xFF91773D),
            900: Color(0xFF7C672E),
          }),
        ).copyWith(secondary: kSecondaryColor),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: kWhite,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(color: kLightText),
        ),
      ),
      // Manejamos la navegación principal en base al estado de autenticación.
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            // Si el usuario está autenticado, verificamos si su perfil está completo.
            return const ProfileCheckPage();
          }
          // Si no hay usuario, mostramos la página de login.
          return const LoginPage();
        },
      ),
    );
  }
}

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

// ----------------------------------------------------
// PÁGINA DE LOGIN
// ----------------------------------------------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String? _errorMessage;

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, ingresa tu contraseña';
    }
    if (value.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres.';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Debe contener al menos una letra mayúscula.';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Debe contener al menos una letra minúscula.';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Debe contener al menos un número.';
    }
    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Inicio de sesión exitoso!')),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String errorMessage;
      if (e.code == 'user-not-found') {
        errorMessage = 'No se encontró un usuario con este correo.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Contraseña incorrecta.';
      } else {
        errorMessage = 'Error al iniciar sesión: ${e.message}';
      }
      setState(() {
        _errorMessage = errorMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Ocurrió un error inesperado.';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text,
            password: _passwordController.text,
          );

      if (!mounted) return;
      // Creamos un documento inicial en Firestore para el nuevo usuario.
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(credential.user!.uid)
          .set({'email': _emailController.text});

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('¡Registro exitoso!')));
      // Navegamos al formulario de perfil después del registro exitoso.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProfileFormPage()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = 'La contraseña es demasiado débil.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Ya existe una cuenta con este correo.';
      } else {
        errorMessage = 'Error al registrar: ${e.message}';
      }
      setState(() {
        _errorMessage = errorMessage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Ocurrió un error inesperado.';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kDarkBackground, kDarkSurface],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Image.asset('assets/Logo-Comonfort.png', width: 250),
                  ),
                  const SizedBox(height: 48),
                  Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: kDarkSurface,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Text(
                              'Iniciar Sesión',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: kPrimaryColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            _buildTextField(
                              controller: _emailController,
                              labelText: 'Correo electrónico',
                              icon: Icons.email,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, ingresa tu correo electrónico';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _passwordController,
                              labelText: 'Contraseña',
                              icon: Icons.lock,
                              obscureText: true,
                              validator: _validatePassword,
                            ),
                            const SizedBox(height: 24),
                            if (_errorMessage != null)
                              Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            const SizedBox(height: 16),
                            _isLoading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ElevatedButton(
                                        onPressed: _login,
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          elevation: 5,
                                          backgroundColor: kPrimaryColor,
                                          foregroundColor: kWhite,
                                        ),
                                        child: const Text(
                                          'Ingresar',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton(
                                        onPressed: _register,
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          side: const BorderSide(
                                            color: kSecondaryColor,
                                          ),
                                          foregroundColor: kSecondaryColor,
                                          backgroundColor: Colors.black,
                                        ),
                                        child: const Text(
                                          'Registrarse',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper para construir los campos de texto del formulario.
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
    void Function()? onTap,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: kWhite),
      keyboardType: keyboardType,
      obscureText: obscureText,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: kAccentText),
        filled: true,
        fillColor: kDarkInputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kSecondaryColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2.0),
        ),
        prefixIcon: Icon(icon, color: kSecondaryColor),
      ),
    );
  }
}

// ----------------------------------------------------
// NUEVA PÁGINA DE FORMULARIO DE PERFIL
// ----------------------------------------------------
class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _curpController = TextEditingController();
  final _ineController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _addressProofController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _curpController.dispose();
    _ineController.dispose();
    _phoneController.dispose();
    _birthdateController.dispose();
    _addressProofController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: kPrimaryColor,
              onPrimary: Colors.black,
              surface: kDarkSurface,
              onSurface: kWhite,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: kDarkBackground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _birthdateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      // Se usa .set con merge: true para no sobrescribir el email inicial
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .set({
            'nombreCompleto': _nameController.text.trim(),
            'nombreUsuario': _usernameController.text.trim(),
            'curp': _curpController.text.trim(),
            'ine': _ineController.text.trim(),
            'telefono': _phoneController.text.trim(),
            'fechaNacimiento': _birthdateController.text.trim(),
            'comprobanteDomicilio': _addressProofController.text.trim(),
          }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil guardado exitosamente.')),
      );

      // Navegamos al Dashboard y eliminamos la página del formulario de la pila.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomePage()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      debugPrint('Error al guardar el perfil: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al guardar el perfil: $e')));
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el correo del usuario autenticado para pre-llenar el campo.
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completar Perfil'),
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
        centerTitle: true,
        automaticallyImplyLeading: false, // Oculta el botón de retroceso.
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kDarkBackground, kDarkSurface],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: kDarkSurface,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Datos de Usuario',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        // Campo de Correo (solo lectura)
                        _buildTextField(
                          controller: TextEditingController(text: userEmail),
                          labelText: 'Correo',
                          icon: Icons.email,
                          readOnly: true,
                          validator: (value) => null, // No necesita validación
                        ),
                        const SizedBox(height: 16),
                        // Campos editables
                        _buildTextField(
                          controller: _nameController,
                          labelText: 'Nombre Completo',
                          icon: Icons.person,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _usernameController,
                          labelText: 'Nombre de Usuario',
                          icon: Icons.account_circle,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _curpController,
                          labelText: 'CURP',
                          icon: Icons.description,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _phoneController,
                          labelText: 'Teléfono',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        // Campo para la fecha de nacimiento
                        _buildTextField(
                          controller: _birthdateController,
                          labelText: 'Fecha de Nacimiento',
                          icon: Icons.calendar_today,
                          readOnly: true,
                          onTap: () => _selectDate(context),
                        ),
                        const SizedBox(height: 16),
                        // Campos para documentos (con nota)
                        _buildTextField(
                          controller: _ineController,
                          labelText: 'INE (placeholder)',
                          icon: Icons.credit_card,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _addressProofController,
                          labelText: 'Comprobante de Domicilio (placeholder)',
                          icon: Icons.home,
                        ),
                        const SizedBox(height: 16),
                        // Placeholder para foto/video
                        const Text(
                          'El campo de Foto/Video requiere una implementación específica para acceder a la cámara o galería. Se omite por ahora.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 5,
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: kWhite,
                                ),
                                child: const Text(
                                  'Guardar Perfil',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper para construir los campos de texto del formulario.
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    void Function()? onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: kWhite),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: kAccentText),
        filled: true,
        fillColor: kDarkInputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kSecondaryColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2.0),
        ),
        prefixIcon: Icon(icon, color: kSecondaryColor),
      ),
      validator:
          validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Campo obligatorio';
            }
            return null;
          },
    );
  }
}

// ----------------------------------------------------
// PÁGINA DE INICIO (HOME PAGE) con Drawer
// ----------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: kSecondaryColor,
        foregroundColor: kWhite,
      ),
      drawer: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(user!.uid)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Drawer(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              !snapshot.data!.exists) {
            final userEmail = user.email ?? 'Usuario de Prueba';
            return Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  UserAccountsDrawerHeader(
                    accountName: Text(
                      userEmail,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: kWhite,
                      ),
                    ),
                    accountEmail: null,
                    currentAccountPicture: const CircleAvatar(
                      backgroundColor: kWhite,
                      child: Icon(Icons.person, size: 40, color: kPrimaryColor),
                    ),
                    decoration: const BoxDecoration(color: kDarkBackground),
                  ),
                  ListTile(
                    leading: const Icon(Icons.article, color: kSecondaryColor),
                    title: const Text(
                      'Publicaciones',
                      style: TextStyle(color: Colors.black),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.person, color: kSecondaryColor),
                    title: const Text(
                      'Mi Perfil',
                      style: TextStyle(color: Colors.black),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings, color: kSecondaryColor),
                    title: const Text(
                      'Configuración',
                      style: TextStyle(color: Colors.black),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: kSecondaryColor),
                    title: const Text(
                      'Cerrar Sesión',
                      style: TextStyle(color: Colors.black),
                    ),
                    onTap: () {
                      _logout(context);
                    },
                  ),
                ],
              ),
            );
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final userEmail = userData['email'] as String? ?? 'Usuario de Prueba';

          return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                UserAccountsDrawerHeader(
                  accountName: Text(
                    userData['nombreCompleto'] ?? userEmail,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kWhite,
                    ),
                  ),
                  accountEmail: Text(
                    userEmail,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  currentAccountPicture: const CircleAvatar(
                    backgroundColor: kWhite,
                    child: Icon(Icons.person, size: 60, color: kPrimaryColor),
                  ),
                  decoration: const BoxDecoration(color: kDarkBackground),
                ),
                ListTile(
                  leading: const Icon(Icons.article, color: kSecondaryColor),
                  title: const Text(
                    'Publicaciones',
                    style: TextStyle(color: Colors.black),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person, color: kSecondaryColor),
                  title: const Text(
                    'Mi Perfil',
                    style: TextStyle(color: Colors.black),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings, color: kSecondaryColor),
                  title: const Text(
                    'Configuración',
                    style: TextStyle(color: Colors.black),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: kSecondaryColor),
                  title: const Text(
                    'Cerrar Sesión',
                    style: TextStyle(color: Colors.black),
                  ),
                  onTap: () {
                    _logout(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '¡Bienvenido a tu Dashboard!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: kWhite,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Tu perfil está completo. Usa el menú superior para navegar.',
                style: TextStyle(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
