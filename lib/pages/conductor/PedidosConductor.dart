import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pedido_model.dart';
import '../../services/conductor_service.dart';
import '../../services/session_service.dart';
import 'DetallePedidoConductor.dart';
import 'HomeConductor.dart';
import 'EscanearQRCamara.dart';

class PedidosConductor extends StatefulWidget {
  const PedidosConductor({super.key});

  @override
  State<PedidosConductor> createState() => _PedidosConductorState();
}

class _PedidosConductorState extends State<PedidosConductor> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<PedidoModel> pedidosPendientes = [];
  List<PedidoModel> pedidosConfirmados = [];
  List<PedidoModel> pedidosEnCamino = [];
  List<PedidoModel> pedidosCompletados = [];
  bool isLoading = true;
  String? conductorId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user?.id != null) {
        conductorId = user!.id!;
        
        final pendientes = await ConductorService.getPedidosConductor(
          conductorId!, 
          estado: 'en_proceso'
        );
        final confirmados = await ConductorService.getPedidosConductor(
          conductorId!, 
          estado: 'confirmado'
        );
        final enCamino = await ConductorService.getPedidosConductor(
          conductorId!, 
          estado: 'en_camino'
        );
        final completados = await ConductorService.getPedidosConductor(
          conductorId!, 
          estado: 'entregado'
        );
        
        setState(() {
          pedidosPendientes = pendientes;
          pedidosConfirmados = confirmados;
          pedidosEnCamino = enCamino;
          pedidosCompletados = completados;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toUpperCase()) {
      case 'EN PROCESO':
        return Colors.orange;
      case 'CONFIRMADO':
        return Colors.blue;
      case 'EN CAMINO':
        return Colors.purple;
      case 'ENTREGADO':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String estado) {
    switch (estado.toUpperCase()) {
      case 'EN PROCESO':
        return 'En Proceso';
      case 'CONFIRMADO':
        return 'Confirmado';
      case 'EN CAMINO':
        return 'En Camino';
      case 'ENTREGADO':
        return 'Entregado';
      default:
        return estado;
    }
  }

  void _verDetallePedido(PedidoModel pedido) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetallePedidoConductor(pedido: pedido),
      ),
    ).then((_) => _loadData()); // Recargar datos al volver
  }

  Future<void> _escanearQR(PedidoModel pedido) async {
    final user = await SessionService.getCurrentUser();
    if (user?.id == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EscanearQRCamara(
          pedidoId: pedido.id!,
          conductorId: user!.id!,
        ),
      ),
    );

    if (result == true) {
      _loadData(); // Recargar datos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido entregado correctamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const ConductorDrawer(),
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
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.green),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ),
                      const Icon(Icons.delivery_dining, color: Colors.green),
                      const SizedBox(width: 6),
                      const Text(
                        'Mis Pedidos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadData,
                      ),
                    ],
                  ),
                ),
                
                // Tabs
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.grey.shade600,
                    tabs: [
                      Tab(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.work, size: 16),
                            Text('En Proceso\n(${pedidosPendientes.length})', 
                                 style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                      Tab(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle, size: 16),
                            Text('Confirmado\n(${pedidosConfirmados.length})', 
                                 style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                      Tab(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.local_shipping, size: 16),
                            Text('En Camino\n(${pedidosEnCamino.length})', 
                                 style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                      Tab(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.done_all, size: 16),
                            Text('Entregado\n(${pedidosCompletados.length})', 
                                 style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Tab Content
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _buildPedidosList(pedidosPendientes, 'EN PROCESO'),
                            _buildPedidosList(pedidosConfirmados, 'CONFIRMADO'),
                            _buildPedidosList(pedidosEnCamino, 'EN CAMINO'),
                            _buildPedidosList(pedidosCompletados, 'ENTREGADO'),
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

  Widget _buildPedidosList(List<PedidoModel> pedidos, String tipoEstado) {
    if (pedidos.isEmpty) {
      IconData icon;
      String mensaje;
      
      switch (tipoEstado) {
        case 'EN PROCESO':
          icon = Icons.work;
          mensaje = 'No tienes pedidos en proceso';
          break;
        case 'CONFIRMADO':
          icon = Icons.check_circle;
          mensaje = 'No tienes pedidos confirmados';
          break;
        case 'EN CAMINO':
          icon = Icons.local_shipping;
          mensaje = 'No tienes pedidos en camino';
          break;
        case 'ENTREGADO':
          icon = Icons.done_all;
          mensaje = 'No tienes pedidos entregados';
          break;
        default:
          icon = Icons.info;
          mensaje = 'No hay pedidos';
      }
      
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(mensaje, style: const TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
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
                  color: _getStatusColor(pedido.estado),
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
                          Text(
                            DateFormat('dd/MM/yyyy HH:mm').format(pedido.createdAt ?? DateTime.now()),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusText(pedido.estado),
                        style: TextStyle(
                          color: _getStatusColor(pedido.estado),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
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
                    if (pedido.estado.toUpperCase() == 'EN CAMINO') ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _escanearQR(pedido),
                          icon: const Icon(Icons.qr_code_scanner, size: 18),
                          label: const Text('Escanear Ticket QR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _verDetallePedido(pedido),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Ver Detalles'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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