import 'package:flutter/material.dart';

class DondeEstaMiCodigo extends StatelessWidget {
  const DondeEstaMiCodigo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              'lib/assets/logo.png', // Asegúrate de que esta ruta sea correcta
              height: 160,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Código de cliente La Suprema',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Tu código de cliente es el número de identificación de un cliente de La Suprema. Tendrás 3 maneras de encontrarlo:',
              style: TextStyle(fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOptionCard(
                  icon: Icons.receipt_long,
                  title: 'Busca en tu\nfactura',
                ),
                _buildOptionCard(
                  icon: Icons.qr_code_scanner,
                  title: 'Escanea el QR\nde tu local',
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              '¿Aún tienes dudas?',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                // Acción para llamar al call center
              },
              icon: const Icon(Icons.phone, size: 18),
              label: const Text(
                'Llama al Call Center',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Volver a pantalla para ingresar código
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Ingresar código de cliente',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({required IconData icon, required String title}) {
    return Container(
      width: 140,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(icon, size: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
