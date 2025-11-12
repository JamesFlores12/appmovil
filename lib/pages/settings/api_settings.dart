import 'package:flutter/material.dart';
import '../../config/api_config.dart';

class ApiSettingsPage extends StatefulWidget {
  const ApiSettingsPage({super.key});

  @override
  State<ApiSettingsPage> createState() => _ApiSettingsPageState();
}

class _ApiSettingsPageState extends State<ApiSettingsPage> {
  final _controller = TextEditingController();
  String _currentUrl = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUrl();
  }

  void _loadCurrentUrl() async {
    final url = await ApiConfig.getBaseUrl();
    setState(() {
      _currentUrl = url;
      _controller.text = url;
    });
  }

  void _autoDetect() async {
    setState(() => _isLoading = true);
    
    ApiConfig.clearCache();
    final url = await ApiConfig.getBaseUrl();
    
    setState(() {
      _currentUrl = url;
      _controller.text = url;
      _isLoading = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Servidor detectado: $url')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Servidor'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'URL del Servidor',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'URL actual: $_currentUrl',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _autoDetect,
              child: _isLoading 
                ? const CircularProgressIndicator()
                : const Text('Auto-detectar Servidor'),
            ),
          ],
        ),
      ),
    );
  }
}