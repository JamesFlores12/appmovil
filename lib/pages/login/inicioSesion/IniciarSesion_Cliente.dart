import 'package:flutter/material.dart';
import '../../home/HomeSuprema.dart';
import '../../conductor/HomeConductor.dart';
import '../Recuperar_Contrasena.dart';
import '../../../services/auth_service.dart';
import '../../../services/session_service.dart';
import '../../../models/user_model.dart';

class IniciarSesionCliente extends StatefulWidget {
  const IniciarSesionCliente({super.key});

  @override
  State<IniciarSesionCliente> createState() => _IniciarSesionClienteState();
}

class _IniciarSesionClienteState extends State<IniciarSesionCliente> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _keepSession = false;
  bool _loading = false;
  String? _errorMsg;

  Future<void> _login() async {
    setState(() {
      _errorMsg = null;
      _loading = true;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final user = await AuthService.login(email, password);
      
      if (user != null) {
        debugPrint("Usuario logueado: ${user.correo}");
        debugPrint("Rol ID del usuario: ${user.rolId}");
        
        // Guardar sesión (persistente si marcó mantener sesión)
        await SessionService.saveUser(user, persistent: _keepSession);
        
        // Verificar rol y navegar a la vista correspondiente
        // ID del rol "Personal de Distribucion": 68aa64c3ad0670bc9e82cca0
        if (user.rolId == '68aa64c3ad0670bc9e82cca0') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeConductor()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeSuprema()),
          );
        }
      } else {
        throw Exception("Credenciales incorrectas");
      }
    } catch (e) {
      debugPrint("Login Error: $e");
      setState(() => _errorMsg = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          ClipPath(
            clipper: BottomWaveClipper(),
            child: Container(
              width: double.infinity,
              color: const Color(0xFFD50000),
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 10),
              child: Column(
                children: [
                  Image.asset('lib/assets/logo.png', width: 160),
                  const SizedBox(height: 12),
                  const Text('Bienvenido',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 8),
                  const Text(
                    'Ingresa tus datos para iniciar\nsesión',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: width * 0.9,
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Celular o correo electrónico',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: width * 0.9,
                    child: TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Contraseña',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: width * 0.9,
                    child: Row(
                      children: [
                        Checkbox(
                          value: _keepSession,
                          onChanged: (v) =>
                              setState(() => _keepSession = v ?? false),
                          side: const BorderSide(color: Colors.white),
                          checkColor: Colors.red,
                          activeColor: Colors.white,
                        ),
                        const Text('Mantener mi sesión iniciada',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  if (_errorMsg != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMsg!,
                      style: const TextStyle(color: Colors.yellow),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: width * 0.5,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 4,
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.black))
                          : const Text('Iniciar sesión',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RecuperarContrasena(),
                ),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('¿Olvidaste tu contraseña?    ',
                    style: TextStyle(fontSize: 14, color: Colors.black)),
                Text('Recuperar',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      color: Colors.black,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 25);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 20);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 50, size.width, size.height - 10);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
