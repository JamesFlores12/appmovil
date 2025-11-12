import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/conductor_service.dart';

class EscanearQRCamara extends StatefulWidget {
  final String pedidoId;
  final String conductorId;

  const EscanearQRCamara({
    super.key,
    required this.pedidoId,
    required this.conductorId,
  });

  @override
  State<EscanearQRCamara> createState() => _EscanearQRCamaraState();
}

class _EscanearQRCamaraState extends State<EscanearQRCamara> {
  MobileScannerController controller = MobileScannerController();
  bool isProcessing = false;
  String? lastScannedCode;
  DateTime? lastScanTime;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: HeaderClipper(),
              child: Container(
                height: 160,
                color: Colors.orange.shade100,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.qr_code_scanner, color: Colors.orange),
                      const SizedBox(width: 6),
                      const Text(
                        'Escanear Ticket QR',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: ValueListenableBuilder(
                          valueListenable: controller.torchState,
                          builder: (context, state, child) {
                            switch (state) {
                              case TorchState.off:
                                return const Icon(Icons.flash_off, color: Colors.grey);
                              case TorchState.on:
                                return const Icon(Icons.flash_on, color: Colors.yellow);
                            }
                          },
                        ),
                        onPressed: () => controller.toggleTorch(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 4,
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: MobileScanner(
                        controller: controller,
                        onDetect: _onDetect,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (isProcessing)
                        const Column(
                          children: [
                            CircularProgressIndicator(color: Colors.orange),
                            SizedBox(height: 16),
                            Text(
                              'Procesando QR...',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                          ],
                        )
                      else
                        const Column(
                          children: [
                            Icon(Icons.qr_code_scanner, size: 48, color: Colors.orange),
                            SizedBox(height: 16),
                            Text(
                              'Apunta la cámara al código QR del ticket',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'El QR se procesará automáticamente',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (!isProcessing && barcodes.isNotEmpty && barcodes.first.rawValue != null) {
      final qrCode = barcodes.first.rawValue!;
      final now = DateTime.now();
      
      // Evitar procesar el mismo QR repetidamente
      if (lastScannedCode == qrCode && 
          lastScanTime != null && 
          now.difference(lastScanTime!).inSeconds < 3) {
        return;
      }
      
      lastScannedCode = qrCode;
      lastScanTime = now;
      _procesarQR(qrCode);
    }
  }

  Future<void> _procesarQR(String qrData) async {
    if (isProcessing) return;
    
    setState(() => isProcessing = true);
    
    try {
      print('QR escaneado: $qrData');
      print('Conductor ID: ${widget.conductorId}');
      print('Pedido esperado: ${widget.pedidoId}');
      
      // Extraer información del QR
      String pedidoId = '';
      String total = '';
      
      if (qrData.contains('PEDIDO:')) {
        final pedidoMatch = RegExp(r'PEDIDO:([a-f0-9]{24})').firstMatch(qrData);
        final totalMatch = RegExp(r'TOTAL:([0-9.]+)').firstMatch(qrData);
        
        if (pedidoMatch != null) {
          pedidoId = pedidoMatch.group(1)!;
        }
        if (totalMatch != null) {
          total = totalMatch.group(1)!;
        }
      } else if (qrData.length == 24) {
        pedidoId = qrData;
      }
      
      if (pedidoId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR inválido'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 1),
          ),
        );
        setState(() => isProcessing = false);
        return;
      }
      
      // VALIDACIÓN CRÍTICA: Verificar que el QR corresponde al pedido actual
      if (pedidoId != widget.pedidoId) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('QR no corresponde al pedido actual\nQR: #${pedidoId.substring(0, 8)} - Esperado: #${widget.pedidoId.substring(0, 8)}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        setState(() => isProcessing = false);
        return;
      }
      
      // Solo mostrar modal si el QR corresponde al pedido correcto
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Confirmar Entrega'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pedido: #${pedidoId.substring(0, 8)}'),
              if (total.isNotEmpty) Text('Total: Bs. $total'),
              const SizedBox(height: 16),
              const Text('¿Confirmar que el pedido ha sido entregado?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirmar Entrega'),
            ),
          ],
        ),
      );
      
      if (confirmar == true) {
        final success = await ConductorService.validarTicketQRConPedido(
          qrData,
          widget.conductorId,
          widget.pedidoId,
        );
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido entregado correctamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: No se pudo entregar el pedido'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => isProcessing = false);
        }
      } else {
        setState(() => isProcessing = false);
      }
    } catch (e) {
      print('Error validando QR: $e');
      setState(() => isProcessing = false);
    }
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 20);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 60, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}