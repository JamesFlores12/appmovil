import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../../../home/HomeSuprema.dart';
import '../../../../config/app_config.dart';

class CrearCuentaCliente extends StatefulWidget {
  const CrearCuentaCliente({super.key});

  @override
  State<CrearCuentaCliente> createState() => _CrearCuentaClienteState();
}

class _CrearCuentaClienteState extends State<CrearCuentaCliente> {
  final _formKey = GlobalKey<FormState>();

  final nombreController = TextEditingController();
  final apellidoController = TextEditingController();
  final correoController = TextEditingController();
  final telefonoController = TextEditingController();
  final codigoAccesoController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool showPassword = false;
  bool showConfirmPassword = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _generarCodigoAcceso();
  }

  void _generarCodigoAcceso() {
    final random = Random();
    final codigo = List.generate(8, (index) => random.nextInt(10)).join();
    codigoAccesoController.text = codigo;
  }

  InputDecoration _input(String hint) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 10 : 14, 
        horizontal: 16
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  bool _esContrasenaValida(String pass) {
    // Validación más simple: mínimo 6 caracteres
    return pass.length >= 6;
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => isSubmitting = true);
    final url = Uri.parse('${AppConfig.baseUrl}/api/v1/usuarios');

    final data = {
      "nombre": nombreController.text.trim(),
      "apellido": apellidoController.text.trim(),
      "correo": correoController.text.trim(),
      "contrasena": passwordController.text.trim(),
      "telefono": telefonoController.text.trim(),
      "codigo_acceso": codigoAccesoController.text.trim(),
    };

    debugPrint('[Registrar] Payload: ${jsonEncode(data)}');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registrando usuario...')),
    );

    try {
      debugPrint('[Registrar] Enviando petición HTTP POST...');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      debugPrint('[Registrar] Código de respuesta: ${res.statusCode}');
      debugPrint('[Registrar] Body: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        debugPrint('[Registrar] Registro exitoso. Navegando a HomeSuprema.');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro exitoso')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeSuprema()),
        );
      } else {
        String mensaje = 'Error al registrar. Intenta nuevamente.';
        try {
          final body = jsonDecode(res.body);
          mensaje = body['error'] ?? body['detail'] ?? mensaje;
        } catch (e) {
          debugPrint('[Registrar] Error al parsear JSON de respuesta: $e');
        }
        _mostrarError(mensaje);
      }
    } catch (e, st) {
      debugPrint('[Registrar] Excepción en petición: $e');
      debugPrint('[Registrar] StackTrace: $st');
      _mostrarError("No se pudo conectar al servidor.");
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _mostrarError(String mensaje) {
    debugPrint('[Error] $mensaje');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(mensaje),
        actions: [
          TextButton(
            child: const Text("Aceptar"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    nombreController.dispose();
    apellidoController.dispose();
    correoController.dispose();
    telefonoController.dispose();
    codigoAccesoController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final isSmallScreen = screenHeight < 700;
    final isVerySmallScreen = screenHeight < 600;
    
    return Scaffold(
      backgroundColor: const Color(0xFFC00000),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.06, 
            vertical: isVerySmallScreen ? 16 : (isSmallScreen ? 24 : 32)
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Image.asset(
                  'lib/assets/logo.png', 
                  height: isVerySmallScreen ? 60 : (isSmallScreen ? 80 : 100),
                  fit: BoxFit.contain,
                ),
                SizedBox(height: isSmallScreen ? 8 : 12),
                Text(
                  "Bienvenido",
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 22 : (isSmallScreen ? 24 : 28),
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Ingresa tus datos para registrarte",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isVerySmallScreen ? 12 : (isSmallScreen ? 13 : 14),
                  ),
                ),
                SizedBox(height: isVerySmallScreen ? 16 : (isSmallScreen ? 24 : 32)),
                _buildTextField(nombreController, "Nombre"),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildTextField(apellidoController, "Apellido"),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildEmailField(),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildTextField(telefonoController, "Teléfono", keyboard: TextInputType.phone),
                SizedBox(height: isSmallScreen ? 8 : 12),
                TextFormField(
                  controller: codigoAccesoController,
                  style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                  decoration: _input("Código de acceso").copyWith(
                    enabled: false,
                    fillColor: Colors.grey[200],
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
                ),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildPasswordField(),
                SizedBox(height: isSmallScreen ? 8 : 12),
                _buildConfirmPasswordField(),
                SizedBox(height: isVerySmallScreen ? 16 : (isSmallScreen ? 20 : 24)),
                SizedBox(
                  width: double.infinity,
                  height: isSmallScreen ? 45 : 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow[700],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: isSubmitting ? null : _registrar,
                    child: isSubmitting
                        ? SizedBox(
                            width: isSmallScreen ? 16 : 20,
                            height: isSmallScreen ? 16 : 20,
                            child: const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.black),
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "Registrarme",
                            style: TextStyle(
                              fontWeight: FontWeight.bold, 
                              color: Colors.black,
                              fontSize: isVerySmallScreen ? 14 : (isSmallScreen ? 15 : 16),
                            ),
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

  Widget _buildTextField(TextEditingController controller, String hint,
      {TextInputType keyboard = TextInputType.text}) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return TextFormField(
      controller: controller,
      decoration: _input(hint),
      keyboardType: keyboard,
      style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
    );
  }

  Widget _buildEmailField() {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return TextFormField(
      controller: correoController,
      keyboardType: TextInputType.emailAddress,
      decoration: _input("Correo electrónico"),
      style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (!v.contains('@')) return 'Correo inválido';
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return TextFormField(
      controller: passwordController,
      obscureText: !showPassword,
      style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      decoration: _input("Nueva contraseña").copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            showPassword ? Icons.visibility : Icons.visibility_off,
            size: isSmallScreen ? 18 : 24,
          ),
          onPressed: () => setState(() => showPassword = !showPassword),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (!_esContrasenaValida(v)) return 'Mínimo 6 caracteres';
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;
    
    return TextFormField(
      controller: confirmController,
      obscureText: !showConfirmPassword,
      style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      decoration: _input("Repetir nueva contraseña").copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            showConfirmPassword ? Icons.visibility : Icons.visibility_off,
            size: isSmallScreen ? 18 : 24,
          ),
          onPressed: () =>
              setState(() => showConfirmPassword = !showConfirmPassword),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Campo requerido';
        if (v != passwordController.text) return 'Las contraseñas no coinciden';
        return null;
      },
    );
  }
}
