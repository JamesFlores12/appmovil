import 'package:flutter/material.dart';
import 'package:la_suprema/pages/login/cliente/clienteAntiguo/ClienteAntiguo.dart';
import 'cliente/clienteNuevo/CrearCuentaCliente.dart';

class RegistroCliente extends StatelessWidget {
  const RegistroCliente({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenHeight < 700;
    final isVerySmallScreen = screenHeight < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFD50000),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight - MediaQuery.of(context).padding.top),
            child: Stack(
              children: [
                // Fondo blanco curvo con borde inferior rojo
                Positioned(
                  top: isVerySmallScreen ? 180 : (isSmallScreen ? 220 : 250),
                  left: 0,
                  right: 0,
                  child: ClipPath(
                    clipper: CurvaHaciaArribaClipper(),
                    child: Container(
                      height: screenHeight,
                      color: Colors.white,
                    ),
                  ),
                ),

                // Contenido principal
                Column(
                  children: [
                    SizedBox(height: isVerySmallScreen ? 40 : (isSmallScreen ? 60 : 80)),

                    // Imagen portada centrada
                    Center(
                      child: Image.asset(
                        'lib/assets/portada.png',
                        height: isVerySmallScreen ? 140 : (isSmallScreen ? 180 : 240),
                        fit: BoxFit.contain,
                      ),
                    ),

                    SizedBox(height: isSmallScreen ? 8 : 16),

                    Text(
                      'Bienvenido',
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 24 : (isSmallScreen ? 28 : 32),
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(height: isVerySmallScreen ? 20 : (isSmallScreen ? 30 : 40)),

                    // Botón Cliente nuevo
                    SizedBox(
                      width: screenWidth * 0.8,
                      height: isSmallScreen ? 50 : 60,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CrearCuentaCliente(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 6,
                        ),
                        child: Text(
                          'Cliente nuevo',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 16 : (isSmallScreen ? 18 : 20),
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: isSmallScreen ? 16 : 24),

                    // Botón Cliente antiguo
                    SizedBox(
                      width: screenWidth * 0.8,
                      height: isSmallScreen ? 50 : 60,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const CrearAntiguoCliente()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 6,
                        ),
                        child: Text(
                          'Cliente antiguo',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 16 : (isSmallScreen ? 18 : 20),
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ClipPath para curva hacia arriba
class CurvaHaciaArribaClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 100);

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 100,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
