import 'package:flutter/material.dart';
import 'Registro_Cliente.dart';
import 'inicioSesion/IniciarSesion_Cliente.dart';
import 'Recuperar_Contrasena.dart';
import 'cliente/clienteNuevo/CrearCuentaCliente.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight - MediaQuery.of(context).padding.top),
            child: Column(
              children: [
                // Parte superior con curva roja y logo
                ClipPath(
                  clipper: BottomWaveClipper(),
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFD50000),
                    padding: EdgeInsets.fromLTRB(
                      screenWidth * 0.06, 
                      isSmallScreen ? 20 : 48, 
                      screenWidth * 0.06, 
                      isSmallScreen ? 40 : 64
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'lib/assets/logo.png',
                          width: screenWidth * 0.4,
                          height: isSmallScreen ? 80 : 120,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: isSmallScreen ? 5 : 10),
                        Text(
                          '¡Bienvenido!',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 24 : 28,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 5 : 10),
                        Text(
                          'Si es la primera vez que ingresas\ndebes registrarte',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isSmallScreen ? 14 : 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: isSmallScreen ? 15 : 25),
                        SizedBox(
                          width: screenWidth * 0.7,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CrearCuentaCliente(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC107),
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.08, 
                                vertical: isSmallScreen ? 12 : 14
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Text(
                              'Registrarme',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 14 : 16,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: isSmallScreen ? 30 : 60),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
                  child: Text(
                    'Si ya tienes una cuenta\ninicia sesión para continuar',
                    style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                    textAlign: TextAlign.center,
                  ),
                ),

                SizedBox(height: isSmallScreen ? 20 : 40),

                SizedBox(
                  width: screenWidth * 0.7,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const IniciarSesionCliente(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.08, 
                        vertical: isSmallScreen ? 12 : 14
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 14 : 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: isSmallScreen ? 20 : 30),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        '¿Olvidaste tu contraseña? ',
                        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RecuperarContrasena(),
                            ),
                          );
                        },
                        child: Text(
                          'Recuperar',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                      ),
                    ],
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
    final Path path = Path();
    path.lineTo(0, size.height - 40);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height - 30,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 60,
      size.width,
      size.height - 20,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
