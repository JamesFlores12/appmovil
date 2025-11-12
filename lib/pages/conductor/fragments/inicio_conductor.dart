import 'package:flutter/material.dart';
import '../../../services/conductor_service.dart';
import '../../../services/session_service.dart';
import '../../../models/pedido_model.dart';
import '../HomeConductor.dart';

class InicioConductor extends StatefulWidget {
  final Function(int)? onPedidosUpdate;
  
  const InicioConductor({super.key, this.onPedidosUpdate});

  @override
  State<InicioConductor> createState() => _InicioConductorState();
}

class _InicioConductorState extends State<InicioConductor> {
  List<PedidoModel> pedidosPendientes = [];
  List<PedidoModel> pedidosCompletados = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await SessionService.getCurrentUser();
      print('Usuario actual: ${user?.id}');
      print('Correo usuario: ${user?.correo}');
      
      if (user?.id != null) {
        final pendientes = await ConductorService.getPedidosPendientesConductor(user!.id!);
        final completados = await ConductorService.getPedidosConductor(user.id!, estado: 'entregado');
        
        setState(() {
          pedidosPendientes = pendientes;
          pedidosCompletados = completados;
          isLoading = false;
        });
        
        widget.onPedidosUpdate?.call(pendientes.length);
      }
    } catch (e) {
      print('Error en _loadData: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: TopCurveClipper(),
            child: Container(
              height: 140,
              color: Colors.green,
              child: Padding(
                padding: const EdgeInsets.only(top: 30, left: 16, right: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset('lib/assets/portada.png', height: 90),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _mostrarAlertaPedidos(),
                      child: Stack(
                        children: [
                          const Icon(Icons.notifications, color: Colors.white, size: 28),
                          if (pedidosPendientes.isNotEmpty)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '${pedidosPendientes.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          top: 120,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Panel de Conductor',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  if (isLoading)
                    const Expanded(child: Center(child: CircularProgressIndicator()))
                  else
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildSummaryCard(
                                    'En Proceso',
                                    pedidosPendientes.length.toString(),
                                    Colors.blue,
                                    Icons.work,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildSummaryCard(
                                    'Completados',
                                    pedidosCompletados.length.toString(),
                                    Colors.green,
                                    Icons.check_circle,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 24),
                            
                            const Text(
                              'Pedidos En Proceso',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            
                            if (pedidosPendientes.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.delivery_dining, size: 60, color: Colors.grey),
                                      SizedBox(height: 12),
                                      Text('No hay pedidos en proceso',
                                          style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: pedidosPendientes.length,
                                itemBuilder: (context, index) {
                                  final pedido = pedidosPendientes[index];
                                  return _buildPedidoCard(pedido, true);
                                },
                              ),
                            
                            const SizedBox(height: 24),
                            
                            const Text(
                              'Completados Recientes',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            
                            if (pedidosCompletados.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text('No hay pedidos completados',
                                      style: TextStyle(color: Colors.grey)),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: pedidosCompletados.take(3).length,
                                itemBuilder: (context, index) {
                                  final pedido = pedidosCompletados[index];
                                  return _buildPedidoCard(pedido, false);
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarAlertaPedidos() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pedidos en Proceso'),
        content: Text('Tienes ${pedidosPendientes.length} pedidos en proceso'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Navegar a la pestaña de pedidos (index 2)
              // Navegar a la pestaña de pedidos usando Navigator
              Navigator.pushNamed(context, '/pedidos-conductor');
            },
            child: const Text('Ver Pedidos'),
          ),
        ],
      ),
    );
  }

  Widget _buildPedidoCard(PedidoModel pedido, bool isPendiente) {
    return GestureDetector(
      onTap: () => _verDetallesPedido(pedido),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getEstadoColor(pedido.estado),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    pedido.estado,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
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
            const SizedBox(height: 8),
            if (pedido.datosUbicacion != null) ...[
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      pedido.datosUbicacion!.direccion,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${pedido.items.length} productos',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'EN PROCESO': return Colors.orange;
      case 'CONFIRMADO': return Colors.blue;
      case 'EN CAMINO': return Colors.purple;
      case 'ENTREGADO': return Colors.green;
      default: return Colors.grey;
    }
  }

  void _verDetallesPedido(PedidoModel pedido) {
    Navigator.pushNamed(
      context, 
      '/detalle-pedido-conductor',
      arguments: pedido,
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(size.width / 2, size.height, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}