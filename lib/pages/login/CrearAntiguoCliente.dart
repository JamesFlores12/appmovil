import 'package:flutter/material.dart';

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

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  void _registrar() {
    if (_formKey.currentState!.validate()) {
      // TODO: Lógica para registrar cliente antiguo
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registro enviado")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD50000), // Rojo fuerte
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

                // Código cliente
                TextFormField(
                  controller: codigoController,
                  decoration: _inputDecoration("Código cliente"),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 12),

                // Correo
                TextFormField(
                  controller: correoController,
                  decoration: _inputDecoration("Correo electrónico"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo requerido';
                    }
                    if (!value.contains('@')) return 'Correo inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Contraseña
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

                // Repetir contraseña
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

                // Botón registrarme
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _registrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107), // Amarillo
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "Registrarme",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black),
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
