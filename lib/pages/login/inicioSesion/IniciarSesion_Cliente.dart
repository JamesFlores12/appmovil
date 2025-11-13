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
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenHeight < 700;
    final isVerySmallScreen = screenHeight < 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight - MediaQuery.of(context).padding.top),
            child: Column(
              children: [
                ClipPath(
                  clipper: BottomWaveClipper(),
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFD50000),
                    padding: EdgeInsets.fromLTRB(
                      screenWidth * 0.06, 
                      isVerySmallScreen ? 20 : (isSmallScreen ? 40 : 60), 
                      screenWidth * 0.06, 
                      10
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'lib/assets/logo.png', 
                          width: screenWidth * 0.35,
                          height: isVerySmallScreen ? 60 : (isSmallScreen ? 80 : 100),
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: isSmallScreen ? 8 : 12),
                        Text(
                          'Bienvenido',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 20 : (isSmallScreen ? 22 : 26),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 4 : 8),
                        Text(
                          'Ingresa tus datos para iniciar\nsesión',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 14 : 16), 
                            color: Colors.white
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: isVerySmallScreen ? 15 : (isSmallScreen ? 20 : 30)),
                        SizedBox(
                          width: screenWidth * 0.85,
                          child: TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              hintText: 'Celular o correo electrónico',
                              hintStyle: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 12 : 16, 
                                horizontal: 20
                              ),
                            ),
                            style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 12 : 20),
                        SizedBox(
                          width: screenWidth * 0.85,
                          child: TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              hintText: 'Contraseña',
                              hintStyle: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 12 : 16, 
                                horizontal: 20
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.grey,
                                  size: isSmallScreen ? 18 : 24,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 8 : 14),
                        SizedBox(
                          width: screenWidth * 0.85,
                          child: Row(
                            children: [
                              Transform.scale(
                                scale: isSmallScreen ? 0.8 : 1.0,
                                child: Checkbox(
                                  value: _keepSession,
                                  onChanged: (v) =>
                                      setState(() => _keepSession = v ?? false),
                                  side: const BorderSide(color: Colors.white),
                                  checkColor: Colors.red,
                                  activeColor: Colors.white,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Mantener mi sesión iniciada',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isVerySmallScreen ? 10 : (isSmallScreen ? 12 : 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_errorMsg != null) ...[
                          SizedBox(height: isSmallScreen ? 5 : 10),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.075),
                            child: Text(
                              _errorMsg!,
                              style: TextStyle(
                                color: Colors.yellow,
                                fontSize: isSmallScreen ? 11 : 13,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        SizedBox(height: isVerySmallScreen ? 10 : (isSmallScreen ? 15 : 20)),
                        SizedBox(
                          width: screenWidth * 0.6,
                          height: isSmallScreen ? 40 : 50,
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
                                ? SizedBox(
                                    width: isSmallScreen ? 16 : 20,
                                    height: isSmallScreen ? 16 : 20,
                                    child: const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation(Colors.black),
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Iniciar sesión',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 14 : 16),
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 20 : (isSmallScreen ? 30 : 40)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 15 : 30),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RecuperarContrasena(),
                        ),
                      );
                    },
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        Text(
                          '¿Olvidaste tu contraseña? ',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 11 : (isSmallScreen ? 12 : 14), 
                            color: Colors.black
                          ),
                        ),
                        Text(
                          'Recuperar',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            color: Colors.black,
                            fontSize: isVerySmallScreen ? 11 : (isSmallScreen ? 12 : 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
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
