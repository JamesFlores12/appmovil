import 'package:flutter/material.dart';
import 'LoginConductor.dart';

class CrearContrasenaConductor extends StatefulWidget {
  const CrearContrasenaConductor({super.key});

  @override
  State<CrearContrasenaConductor> createState() =>
      _CrearContrasenaConductorState();
}

class _CrearContrasenaConductorState extends State<CrearContrasenaConductor> {
  final pass1 = TextEditingController();
  final pass2 = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD50000),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 80),
              const Text(
                "Crear contraseña",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Juan Perez\n2035TXU\nSucursal: Planta Cochabamba",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    TextField(
                      controller: pass1,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "Nueva contraseña",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: pass2,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "Confirmar contraseña",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 4,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginConductor(),
                            ),
                          );
                        },
                        child: const Text(
                          "Activar mi cuenta",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Curva blanca inferior
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipPath(
              clipper: CurvaInferiorClipper(),
              child: Container(
                height: 150,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clipper para fondo curvo inferior
class CurvaInferiorClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 60,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
