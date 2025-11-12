import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:la_suprema/pages/login/inicioSesion/IniciarSesion_Cliente.dart';

class CrearAntiguoCliente extends StatefulWidget {
  const CrearAntiguoCliente({super.key});

  @override
  State<CrearAntiguoCliente> createState() => _CrearAntiguoClienteState();
}

class _CrearAntiguoClienteState extends State<CrearAntiguoCliente> {
  final _formKey = GlobalKey<FormState>();
  final codigoController = TextEditingController();
  final correoController = TextEditingController();
  final passController = TextEditingController();
  final repeatPassController = TextEditingController();

  bool showPassword = false;
  bool showRepeatPassword = false;

  static const String baseUrl = 'http://127.0.0.1:8000/api/v1/usuarios';

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  @override
  void dispose() {
    codigoController.dispose();
    correoController.dispose();
    passController.dispose();
    repeatPassController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_formKey.currentState!.validate()) {
      final codigo = codigoController.text.trim();
      final correo = correoController.text.trim();
      final contrasena = passController.text.trim();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verificando código...")),
      );

      try {
        final buscarResponse = await http.post(
          Uri.parse('$baseUrl/buscar-por-codigo'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'codigo': codigo}),
        );

        if (buscarResponse.statusCode != 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Código no encontrado o inválido.")),
          );
          return;
        }

        final userData = jsonDecode(buscarResponse.body);
        final userId = userData['id'];

        final putResponse = await http.put(
          Uri.parse('$baseUrl/$userId'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'correo': correo, 'contrasena': contrasena}),
        );

        if (putResponse.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Registro exitoso. Ya puedes iniciar sesión."),
            ),
          );

          _formKey.currentState!.reset();
          codigoController.clear();
          correoController.clear();
          passController.clear();
          repeatPassController.clear();

            Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const IniciarSesionCliente(),
                      ),
                    );
        } else {
          final Map<String, dynamic> errorBody = jsonDecode(putResponse.body);
          final errorMsg = errorBody['detail'] ?? 'Error al actualizar usuario.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg)),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error de red o inesperado: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD50000),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Image.asset('lib/assets/logo.png', height: 90),
                const SizedBox(height: 20),
                const Text(
                  'Bienvenido',
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Ingresa tus datos para registrarte',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 32),

                TextFormField(
                  controller: codigoController,
                  decoration: _inputDecoration("Código cliente"),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: correoController,
                  decoration: _inputDecoration("Correo electrónico"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo requerido';
                    }
                    final emailRegex = RegExp(
                        r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                    if (!emailRegex.hasMatch(value)) {
                      return 'Correo inválido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: passController,
                  obscureText: !showPassword,
                  decoration: _inputDecoration("Nueva contraseña").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(showPassword
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () =>
                          setState(() => showPassword = !showPassword),
                    ),
                  ),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: repeatPassController,
                  obscureText: !showRepeatPassword,
                  decoration:
                      _inputDecoration("Repetir nueva contraseña").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(showRepeatPassword
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () => setState(
                          () => showRepeatPassword = !showRepeatPassword),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo requerido';
                    }
                    if (value != passController.text) {
                      return 'Las contraseñas no coinciden';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _registrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "Registrarme",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
