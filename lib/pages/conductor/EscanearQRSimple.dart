import 'package:flutter/material.dart';
import '../../services/conductor_service.dart';
import '../../services/session_service.dart';
import '../../models/pedido_model.dart';
import 'EscanearQRFuncional.dart';

class EscanearQRSimple extends StatefulWidget {
  const EscanearQRSimple({super.key});

  @override
  State<EscanearQRSimple> createState() => _EscanearQRSimpleState();
}

class _EscanearQRSimpleState extends State<EscanearQRSimple> {
  List<PedidoModel> pedidosEnCamino = [];
  bool isLoading = true;
  String? conductorId;

  @override
  void initState() {
    super.initState();
    _loadPedidosEnCamino();
  }

  Future<void> _loadPedidosEnCamino() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user?.id != null) {
        conductorId = user!.id!;
        final pedidos = await ConductorService.getPedidosConductor(
          conductorId!,
          estado: 'en_camino',
        );
        setState(() {
          pedidosEnCamino = pedidos;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _escanearPedido(PedidoModel pedido) async {
    if (conductorId == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EscanearQRFuncional(
          pedidoId: pedido.id!,
          conductorId: conductorId!,
        ),
      ),
    );

    if (result == true) {
      _loadPedidosEnCamino(); // Recargar lista
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido entregado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    }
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
                color: Colors.green.shade100,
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
                      const Icon(Icons.qr_code_scanner, color: Colors.green),
                      const SizedBox(width: 6),
                      const Text(
                        'Escanear QR',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadPedidosEnCamino,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : pedidosEnCamino.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.local_shipping, size: 80, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text(
                                    'No tienes pedidos en camino',
                                    style: TextStyle(fontSize: 18, color: Colors.grey),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Los pedidos deben estar "EN CAMINO"\npara poder escanear el ticket',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'Pedidos en Camino (${pedidosEnCamino.length})',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    itemCount: pedidosEnCamino.length,
                                    itemBuilder: (context, index) {
                                      final pedido = pedidosEnCamino[index];
                                      return _buildPedidoCard(pedido);
                                    },
                                  ),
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

  Widget _buildPedidoCard(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${pedido.id?.substring(0, 8) ?? 'N/A'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'EN CAMINO',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.local_shipping, color: Colors.white, size: 32),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shopping_bag, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text('${pedido.items.length} productos'),
                    const Spacer(),
                    Text(
                      'Bs. ${pedido.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                if (pedido.datosUbicacion != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pedido.datosUbicacion!.direccion,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _escanearPedido(pedido),
                    icon: const Icon(Icons.qr_code_scanner, size: 18),
                    label: const Text('Escanear Ticket QR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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