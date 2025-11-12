import 'package:flutter/material.dart';

class LoginConductor extends StatefulWidget {
  const LoginConductor({super.key});

  @override
  State<LoginConductor> createState() => _LoginConductorState();
}

class _LoginConductorState extends State<LoginConductor> {
  final ciController = TextEditingController();
  final passController = TextEditingController();
  final newPassController = TextEditingController();
  bool obscurePass = true;
  bool obscureNewPass = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD50000),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pop(context); // o tu lógica de navegación
                  },
                ),
                const SizedBox(height: 10),

                // 🧑‍🍳 Logo de La Suprema
                Center(
                  child: Image.asset(
                    'lib/assets/portada.png', // reemplázalo si tiene otro nombre
                    height: 200,
                  ),
                ),
                const SizedBox(height: 20),

                // 🔤 Título
                const Center(
                  child: Text(
                    "Iniciar sesión",
                    style: TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // 🆔 Campo CI
                campoTexto(ciController, "Cédigo de Identidad", false),
                const SizedBox(height: 16),

                // 🔒 Contraseña
                campoTexto(passController, "Contraseña", obscurePass,
                    toggleObscure: () {
                  setState(() => obscurePass = !obscurePass);
                }, isPassword: true),

                const SizedBox(height: 16),

                // 🔒 Nueva contraseña
                campoTexto(
                    newPassController, "Nueva contraseña", obscureNewPass,
                    toggleObscure: () {
                  setState(() => obscureNewPass = !obscureNewPass);
                }, isPassword: true),

                const SizedBox(height: 30),

                // 🟡 Botón
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      // tu lógica de login
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[600],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      "Iniciar sesión",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🧩 Widget reutilizable para campos de texto
  Widget campoTexto(TextEditingController controller, String hint, bool obscure,
      {VoidCallback? toggleObscure, bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          hintText: hint,
          border: InputBorder.none,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: toggleObscure,
                )
              : null,
        ),
      ),
    );
  }
}
