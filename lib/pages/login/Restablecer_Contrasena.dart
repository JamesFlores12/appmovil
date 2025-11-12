import 'package:flutter/material.dart';

class RestablecerContrasena extends StatefulWidget {
  const RestablecerContrasena({super.key});

  @override
  State<RestablecerContrasena> createState() => _RestablecerContrasenaState();
}

class _RestablecerContrasenaState extends State<RestablecerContrasena> {
  bool _showPassword = false;
  bool _showRepeatPassword = false;
  bool _keepSession = true;

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _repeatPasswordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Fondo curvo rosa
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: BottomCurveClipper(),
              child: Container(
                height: 200,
                color: const Color(0xFFFFEBEE),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Restablecer contraseña',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 20),
                // Nueva contraseña
                TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    labelText: 'Nueva Contraseña',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_showPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.blue.shade50,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Debes usar al menos:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text('• Mínimo 10 caracteres'),
                          Text('• 1 Letras Mayúscula'),
                          Text('• 1 Letras Minúscula'),
                          Text('• 1 Número'),
                          Text('• 1 Carácter especial ej: (.,-?!@#\$%*)'),
                          Text('• Sin espacios'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                // Repetir contraseña
                TextField(
                  controller: _repeatPasswordController,
                  obscureText: !_showRepeatPassword,
                  decoration: InputDecoration(
                    labelText: 'Repetir Contraseña',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_showRepeatPassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () {
                        setState(() {
                          _showRepeatPassword = !_showRepeatPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                // Checkbox mantener sesión
                Row(
                  children: [
                    Checkbox(
                      value: _keepSession,
                      onChanged: (value) {
                        setState(() {
                          _keepSession = value!;
                        });
                      },
                    ),
                    const Text('Mantener mi sesión iniciada'),
                  ],
                ),

                const Spacer(),

                Center(
                  child: Image.asset(
                    'lib/assets/password_reset.png', // coloca aquí tu imagen
                    height: 150,
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Validar y enviar nueva contraseña
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Actualizar contraseña',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Curva inferior
class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 30);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 60, size.width, size.height - 20);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
