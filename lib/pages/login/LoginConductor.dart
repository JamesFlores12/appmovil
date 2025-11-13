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
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenHeight < 700;
    final isVerySmallScreen = screenHeight < 600;
    
    return Scaffold(
      backgroundColor: const Color(0xFFD50000),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: isSmallScreen ? 8 : 16),
                IconButton(
                  icon: Icon(
                    Icons.arrow_back, 
                    color: Colors.white,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                SizedBox(height: isSmallScreen ? 5 : 10),

                // Logo de La Suprema
                Center(
                  child: Image.asset(
                    'lib/assets/portada.png',
                    height: isVerySmallScreen ? 120 : (isSmallScreen ? 150 : 200),
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 10 : 20),

                // Título
                Center(
                  child: Text(
                    "Iniciar sesión",
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 22 : (isSmallScreen ? 26 : 30),
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 15 : (isSmallScreen ? 20 : 30)),

                // Campo CI
                campoTexto(ciController, "Cédigo de Identidad", false),
                SizedBox(height: isSmallScreen ? 12 : 16),

                // Contraseña
                campoTexto(passController, "Contraseña", obscurePass,
                    toggleObscure: () {
                  setState(() => obscurePass = !obscurePass);
                }, isPassword: true),

                SizedBox(height: isSmallScreen ? 12 : 16),

                // Nueva contraseña
                campoTexto(
                    newPassController, "Nueva contraseña", obscureNewPass,
                    toggleObscure: () {
                  setState(() => obscureNewPass = !obscureNewPass);
                }, isPassword: true),

                SizedBox(height: isVerySmallScreen ? 20 : (isSmallScreen ? 25 : 30)),

                // Botón
                SizedBox(
                  width: double.infinity,
                  height: isSmallScreen ? 45 : 55,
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
                    child: Text(
                      "Iniciar sesión",
                      style: TextStyle(
                        fontSize: isVerySmallScreen ? 14 : (isSmallScreen ? 16 : 18),
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 20 : 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget reutilizable para campos de texto
  Widget campoTexto(TextEditingController controller, String hint, bool obscure,
      {VoidCallback? toggleObscure, bool isPassword = false}) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16, 
            vertical: isSmallScreen ? 12 : 16
          ),
          hintText: hint,
          hintStyle: TextStyle(fontSize: isSmallScreen ? 12 : 14),
          border: InputBorder.none,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                    size: isSmallScreen ? 18 : 24,
                  ),
                  onPressed: toggleObscure,
                )
              : null,
        ),
      ),
    );
  }
}
