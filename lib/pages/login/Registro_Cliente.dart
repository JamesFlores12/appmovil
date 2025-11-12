import 'package:flutter/material.dart';
import 'package:la_suprema/pages/login/cliente/clienteAntiguo/ClienteAntiguo.dart';
import 'cliente/clienteNuevo/CrearCuentaCliente.dart';

class RegistroCliente extends StatelessWidget {
  const RegistroCliente({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFD50000), // Rojo
      body: Stack(
        children: [
          // Fondo blanco curvo con borde inferior rojo
          Positioned(
            top: 250,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: CurvaHaciaArribaClipper(),
              child: Container(
                height: 500,
                color: Colors.white,
              ),
            ),
          ),

          // Contenido principal
          Column(
            children: [
              const SizedBox(height: 80),

              // Imagen portada centrada
              Center(
                child: Image.asset(
                  'lib/assets/portada.png',
                  height: 240,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Bienvenido',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 40),

              // Botón Cliente nuevo
              SizedBox(
                width: width * 0.85,
                height: 60,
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
                    backgroundColor: const Color(0xFFFFC107), // Amarillo
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 6,
                  ),
                  child: const Text(
                    'Cliente nuevo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Botón Cliente antiguo
              SizedBox(
                width: width * 0.85,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const CrearAntiguoCliente()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107), // Amarillo
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 6,
                  ),
                  child: const Text(
                    'Cliente antiguo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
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
